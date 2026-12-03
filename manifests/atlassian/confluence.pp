class profiles::atlassian::confluence (
  String                     $servername,
  String                     $version,
  String                     $java_opts,
  String                     $database_password,
  String                     $database_host     = '127.0.0.1',
  Boolean                    $lvm               = false,
  Boolean                    $vault_enabled     = false,
  Optional[String]           $volume_group      = undef,
  Optional[String]           $volume_size       = undef,
  Boolean                    $manage_homedir    = false,
  Array                      $serveraliases     = [],
  Integer[17, 21]            $java_version      = 17,
  String                     $initial_heap_size = '1024m',
  String                     $maximum_heap_size = '1024m',
  Boolean                    $cleanup_old_versions = false,
  Boolean                    $manage_service    = true,
  Integer[0]                 $versions_to_keep  = 1
) inherits ::profiles {

  $database_user = 'confluenceuser'
  $database_name = 'confluencedb'
  $dburl_params  = "sessionVariables=transaction_isolation='READ-COMMITTED'"
  $dburl         = "jdbc:mysql://${database_host}:3306/${$database_name}?${dburl_params}"
  $homedir       = '/home/confluence'
  $upm_configdir = "${homedir}/upmconfig"
  $upm_truststore = "${upm_configdir}/truststore"
  $atlassian_upm_certificates = [
    'atlassian_mpac_intermediate_ca_v1.crt',
    'atlassian_mpac_intermediate_ca_v2.crt',
    'atlassian_mpac_root_ca_v1.crt'
  ]

  if $database_host == '127.0.0.1' {
    $database_host_remote    = false
  } else {
    $database_host_remote    = true
  }

  include ::profiles::java
  include ::profiles::apache

  profiles::apache::vhost::reverse_proxy { "http://${servername}":
    destination         => 'http://127.0.0.1:8090/',
    serveraliases       => $serveraliases,
    support_websockets  => true
  }

  realize Group['confluence']
  realize User['confluence']
  realize Apt::Source['publiq-tools']
  realize Package['mysql-connector-j']

  # setup storage
  if ($lvm == true) and ($manage_homedir == false) {
    unless ($volume_group and $volume_size) {
      fail("with LVM enabled, expects a value for 'volume_group' and 'volume_size'")
    }

    profiles::lvm::mount { 'confluence_homedir':
      volume_group => $volume_group,
      size         => $volume_size,
      mountpoint   => '/home/confluence',
      fs_type      => 'ext4',
      owner        => 'confluence',
      group        => 'confluence',
      require      => [Group['confluence'], User['confluence']]
    }
  } else {
    file { $homedir:
      ensure  => 'directory',
      owner   => 'confluence',
      group   => 'confluence',
      require => [Group['confluence'], User['confluence']]
    }
  }

  # configure database
  mysql_database { $database_name:
    charset => 'utf8mb4',
    collate => 'utf8mb4_bin'
  }

  profiles::mysql::app_user { "${database_user}@${database_name}":
    password => $database_password,
    remote   => $database_host_remote,
    require  => Mysql_database[$database_name]
  }

  # install confluence
  class { 'confluence':
    version                 => $version,
    installdir              => '/opt/confluence',
    homedir                 => $homedir,
    manage_homedir          => $manage_homedir,
    tomcat_port             => 8090,
    manage_user             => false,
    javahome                => "/usr/lib/jvm/java-${java_version}-openjdk-amd64",
    jvm_type                => "openjdk-${java_version}",
    mysql_connector         => false,
    jvm_xms                 => $initial_heap_size,
    jvm_xmx                 => $maximum_heap_size,
    java_opts               => $java_opts,
    manage_service          => $manage_service,
    tomcat_proxy            => {
                                 proxyName => $servername,
                                 proxyPort => '443',
                                 scheme    => 'https'
                               }
  }

  if $cleanup_old_versions {
    $confluence_current_version_dir = "atlassian-confluence-${version}"
    $confluence_old_versions        = ($facts['confluence_installed_versions'].lest || { [] }) - [$confluence_current_version_dir]
    $confluence_versions_to_remove  = $confluence_old_versions[$versions_to_keep, -1]

    $confluence_versions_to_remove.each |String $old_version_dir| {
      file { "/opt/confluence/${old_version_dir}":
        ensure  => absent,
        force   => true,
        require => Class['confluence'],
      }
    }
  }

  file { $upm_configdir:
    ensure => 'directory',
    owner  => 'root',
    group  => 'root',
    mode   => '0755'
  }

  file { $upm_truststore:
    ensure  => 'directory',
    owner   => 'root',
    group   => 'root',
    mode    => '0755',
    require => File[$upm_configdir]
  }

  $atlassian_upm_certificates.each |$certificate| {
    file { "${upm_truststore}/${certificate}":
      ensure  => 'file',
      owner   => 'root',
      group   => 'root',
      mode    => '0644',
      source  => "puppet:///modules/profiles/atlassian/confluence/upmconfig/truststore/${certificate}",
      require => File[$upm_truststore]
    }
  }

  if $vault_enabled {
    $vault_token = lookup('vault:atlassian/vault_token')
    $vault_url   = lookup('data::vault::url')

    @@profiles::vault::renew_token { "profiles::atlassian::confluence ${environment} ${trusted['certname']}":
      token_value => $vault_token['token']
    }

    systemd::dropin_file { 'override.conf':
      unit    => 'confluence.service',
      content => "[Service]\nEnvironment=\"SECRET_STORE_VAULT_TOKEN=${vault_token['token']}\""
    }

    $database_credential = {
      "mount"    => "puppet",
      "path"     => "${environment}/atlassian/confluence",
      "key"      => "mysql_password",
      "endpoint" => $vault_url
    }

    $config = {
      'hibernate.connection.url'          => $dburl,
      'hibernate.connection.username'     => $database_user,
      'hibernate.connection.password'     => regsubst(stdlib::to_json($database_credential),'"','\"',"G"),
      'hibernate.connection.driver_class' => 'com.mysql.cj.jdbc.Driver',
      'jdbc.password.decrypter.classname' => 'com.atlassian.secrets.store.vault.VaultSecretStore'
    }
  } else {
    $config = {
      'hibernate.connection.url'          => $dburl,
      'hibernate.connection.username'     => $database_user,
      'hibernate.connection.password'     => $database_password,
      'hibernate.connection.driver_class' => 'com.mysql.cj.jdbc.Driver'
    }
  }

  $config.each |$key, $value| {
    confluence::conf { $key:
      value   => $value
    }
  }

  file { 'Confluence mysql-connector-j':
    ensure  => 'link',
    path    => "/opt/confluence/atlassian-confluence-${version}/confluence/WEB-INF/lib/mysql-connector-j.jar",
    source  => '/usr/share/java/mysql-connector-j.jar',
    require => [Package['mysql-connector-j'], Class['confluence']]
  }

  cron { 'remove-old-confluence-backups':
    command     => "/usr/bin/find /home/confluence/backups -mtime +1 -name '*.zip' -delete",
    environment => ['MAILTO=infra+cron@publiq.be'],
    user        => 'root',
    hour        => '3',
    minute      => '40'
  }

  # include ::profiles::atlassian::confluence::monitoring
  # include ::profiles::atlassian::confluence::metrics
  # include ::profiles::atlassian::confluence::backup
  # include ::profiles::atlassian::confluence::logging
}
