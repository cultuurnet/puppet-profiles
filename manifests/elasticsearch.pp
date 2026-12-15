class profiles::elasticsearch (
  Optional[String]               $version                             = undef,
  Integer                        $major_version                       = if $version { Integer(split($version, /\./)[0]) } else { 5 },
  Boolean                        $secure_remote_access                = false,
  Optional[String]               $secure_remote_access_user           = undef,
  Optional[String]               $secure_remote_access_password       = undef,
  Optional[String]               $secure_remote_access_plugin_version = undef,
  Boolean                        $lvm                                 = false,
  Optional[String]               $volume_group                        = undef,
  Optional[String]               $volume_size                         = undef,
  Optional[String]               $log_volume_size                     = undef,
  String                         $initial_heap_size                   = '512m',
  String                         $maximum_heap_size                   = '512m',
  Boolean                        $backup                              = true,
  Boolean                        $backup_lvm                          = false,
  Optional[String]               $backup_volume_group                 = undef,
  Optional[String]               $backup_volume_size                  = undef,
  Integer                        $backup_hour                         = 0,
  Integer                        $backup_retention_days               = 7,
  Variant[String, Array[String]] $jvm_options                         = [],
  Integer                        $log_retention_days                  = 7,
  # Index names (wildcards allowed) eligible for automatic deletion once
  # older than $index_retention_days
  Array[String]                  $index_retention_patterns            = [],
  Integer                        $index_retention_days                = 90,
  # If set, matching indices are snapshotted to this S3 bucket before being deleted
  Optional[String]               $archive_bucket                      = undef,
  Optional[String]               $archive_access_key_id               = undef,
  Optional[String]               $archive_secret_access_key           = undef
) inherits ::profiles {

  if ($version and $major_version) {
    if Integer(split($version, /\./)[0]) != $major_version {
      fail("Profiles::Elasticsearch: incompatible combination of 'version' and 'major_version' parameters")
    }
  }

  if ($major_version >= 8) {
    $xpack_config = {
                      'xpack.security.enabled'               => false,
                      'xpack.security.transport.ssl.enabled' => false,
                      'xpack.security.http.ssl.enabled'      => false
                    }
  } else {
    $xpack_config = {}
  }

  $datadir      = '/var/lib/elasticsearch'
  $logdir        = '/var/log/elasticsearch'
  $log_retention = max(0, $log_retention_days - 1)

  contain ::profiles::java

  realize Apt::Source["elastic-${major_version}.x"]
  realize Group['elasticsearch']
  realize User['elasticsearch']

  if $lvm {
    unless ($volume_group and $volume_size) {
      fail("with LVM enabled, expects a value for both 'volume_group' and 'volume_size'")
    }

    profiles::lvm::mount { 'elasticsearchdata':
      volume_group => $volume_group,
      size         => $volume_size,
      mountpoint   => '/data/elasticsearch',
      fs_type      => 'ext4',
      owner        => 'elasticsearch',
      group        => 'elasticsearch',
      require      => [Group['elasticsearch'], User['elasticsearch']],
      before       => Class['::elasticsearch']
    }

    mount { $datadir:
      ensure  => 'mounted',
      device  => '/data/elasticsearch',
      fstype  => 'none',
      options => 'rw,bind',
      require => [Profiles::Lvm::Mount['elasticsearchdata'], File[$datadir]],
      before  => Class['elasticsearch']
    }

    if $log_volume_size {
      profiles::lvm::mount { 'elasticsearchlogs':
        volume_group => $volume_group,
        size         => $log_volume_size,
        mountpoint   => '/data/elasticsearchlogs',
        fs_type      => 'ext4',
        owner        => 'elasticsearch',
        group        => 'elasticsearch',
        require      => [Group['elasticsearch'], User['elasticsearch']],
        before       => Class['::elasticsearch']
      }

      file { $logdir:
        ensure  => 'directory',
        owner   => 'elasticsearch',
        group   => 'elasticsearch',
        require => [Group['elasticsearch'], User['elasticsearch']],
        before  => Class['elasticsearch']
      }

      mount { $logdir:
        ensure  => 'mounted',
        device  => '/data/elasticsearchlogs',
        fstype  => 'none',
        options => 'rw,bind',
        require => [Profiles::Lvm::Mount['elasticsearchlogs'], File[$logdir]],
        before  => Class['elasticsearch']
      }
    }
  }

  file { $datadir:
    ensure  => 'directory',
    owner   => 'elasticsearch',
    group   => 'elasticsearch',
    require => [Group['elasticsearch'], User['elasticsearch']],
    before  => Class['elasticsearch']
  }

  augeas { 'elasticsearch-remove-heap-configuration-from-jvm.options':
    lens    => 'SimpleLines.lns',
    incl    => '/etc/elasticsearch/jvm.options',
    context => '/files/etc/elasticsearch/jvm.options',
    changes => [
                 "rm *[. =~ regexp('^-Xms.*')]",
                 "rm *[. =~ regexp('^-Xmx.*')]"
               ],
    require => Class['elasticsearch::package'],
    before  => Class['elasticsearch::config']
  }

  if $secure_remote_access {
    unless ($secure_remote_access_user and $secure_remote_access_password and $secure_remote_access_plugin_version) {
      fail("with secure_remote_access enabled, expects a value for 'secure_remote_access_user', 'secure_remote_access_password' and 'secure_remote_access_plugin_version'")
    }

    include ::profiles::firewall::rules

    realize Apt::Source['publiq-tools']

    package { 'elasticsearch-readonlyrest':
      ensure  => "${secure_remote_access_plugin_version}-es${version}",
      require => Apt::Source['publiq-tools'],
      before  => Class['elasticsearch']
    }

    realize Firewall['600 accept elasticsearch http traffic']
    realize Firewall['600 accept elasticsearch cluster traffic']

    $remote_access_plugins = {
                               'readonlyrest' => {
                                 'source'     => "/opt/elasticsearch-readonlyrest/v${secure_remote_access_plugin_version}_es${version}.zip"
                             }
    }
    $remote_access_config  = {
                               'network.host'                           => [$facts['networking']['interfaces']['eth0']['ip'], '127.0.0.1'],
                               'http.cors.enabled'                      => true,
                               'http.cors.allow-origin'                 => '*',
                               'http.cors.allow-methods'                => 'OPTIONS, HEAD, GET, POST, PUT, DELETE',
                               'http.cors.allow-headers'                => 'X-Requested-With, X-Auth-Token, Content-Type, Content-Length',
                               'readonlyrest.enable'                    => true,
                               'readonlyrest.response_if_req_forbidden' => 'Access denied!!!',
                               'readonlyrest.access_control_rules'      => [
                                 {
                                   'name'     => 'Accept all local requests without authentication',
                                   'type'     => 'allow',
                                   'hosts'    => ['127.0.0.1']
                                 },
                                 {
                                   'name'     => 'Accept all write requests with basic authentication',
                                   'auth_key' => "${secure_remote_access_user}:${secure_remote_access_password}",
                                   'type'     => 'allow',
                                   'methods'  => ['POST','PUT','DELETE']
                                 },
                                 {
                                   'name'     => 'Accept all read requests without authentication',
                                   'type'     => 'allow',
                                   'indices'  => ['*'],
                                   'actions'  => ['indices:data/read/*']
                                 },
                                 {
                                   'name'     => 'Deny all write requests',
                                   'type'     => 'forbid',
                                   'indices'  => ['*'],
                                   'actions'  => ['indices:data/write/*']
                                 }
                               ]
    }
  } else {
    $remote_access_plugins = {}
    $remote_access_config  = {}
  }

  class { '::elasticsearch':
    version           => $version ? {
                           undef   => false,
                           default => $version
                         },
    manage_repo       => false,
    api_timeout       => 30,
    restart_on_change => true,
    datadir           => $datadir,
    manage_datadir    => false,
    manage_logdir     => $log_volume_size ? {
                           undef   => true,
                           default => false
                         },
    config            => {} + $remote_access_config + $xpack_config,
    jvm_options       => ['-XX:+IgnoreUnrecognizedVMOptions'] + [$jvm_options].flatten,
    plugins           => {} + $remote_access_plugins,
    init_defaults     => {
                           'ES_JAVA_OPTS' => "\"-Xms${initial_heap_size} -Xmx${maximum_heap_size}\""
                         },
    require           => [Apt::Source["elastic-${major_version}.x"], Class['::profiles::java']]
  }

  class { 'profiles::elasticsearch::backup':
    schedule       => $backup,
    lvm            => $backup_lvm,
    volume_group   => $backup_volume_group,
    volume_size    => $backup_volume_size,
    dump_hour      => $backup_hour,
    retention_days => $backup_retention_days,
    require        => Class['::elasticsearch']
  }

  cron { 'elasticsearch_log_retention':
    environment => ['MAILTO=infra+cron@publiq.be'],
    command     => "/usr/bin/find /var/log/elasticsearch -type f -name \"*.log\" -mtime +${log_retention} -exec rm {} \\;",
    hour        => '0',
    minute      => '0'
  }

  if !empty($index_retention_patterns) {
    if $archive_bucket {
      # Credentials for the "archive" S3 repository the index retention script snapshots to.
      # Not through the module's $secrets: its keystore provider writes to /etc/elasticsearch/<instance>/,
      # which Elasticsearch never reads. The value is passed through the environment to keep it out of logs.
      $archive_secrets = {
                           's3.client.archive.access_key' => $archive_access_key_id,
                           's3.client.archive.secret_key' => $archive_secret_access_key
                         }

      $archive_secrets.each |$setting, $value| {
        exec { "elasticsearch-keystore ${setting}":
          command     => "printf '%s' \"\${KEYSTORE_VALUE}\" | /usr/share/elasticsearch/bin/elasticsearch-keystore add --force --stdin ${setting}",
          unless      => "/usr/share/elasticsearch/bin/elasticsearch-keystore list | grep -qx '${setting}'",
          environment => ["KEYSTORE_VALUE=${value}"],
          provider    => 'shell',
          require     => Class['elasticsearch'],
          notify      => Exec['elasticsearch reload secure settings']
        }
      }

      exec { 'elasticsearch reload secure settings':
        command     => '/usr/bin/curl -sf -X POST http://localhost:9200/_nodes/reload_secure_settings',
        refreshonly => true
      }
    }

    file { 'elasticsearch-index-retention':
      ensure  => 'file',
      path    => '/usr/local/bin/elasticsearch-index-retention.sh',
      owner   => 'root',
      group   => 'root',
      mode    => '0750',
      content => template('profiles/elasticsearch/index_retention.sh.erb'),
    }

    cron { 'elasticsearch-index-retention':
      command     => '/usr/local/bin/elasticsearch-index-retention.sh >> /var/log/elasticsearch-index-retention.log 2>&1',
      environment => ['MAILTO=infra+cron@publiq.be'],
      user        => 'root',
      hour        => '3',
      minute      => '0',
      require     => File['elasticsearch-index-retention'],
    }
  }

  # include ::profiles::elasticsearch::logging
  # include ::profiles::elasticsearch::monitoring
  # include ::profiles::elasticsearch::metrics
}
