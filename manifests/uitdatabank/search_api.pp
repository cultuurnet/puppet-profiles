class profiles::uitdatabank::search_api (
  String                         $servername,
  Variant[String, Array[String]] $serveraliases            = [],
  Optional[String]               $elasticsearch_servername = undef,
  Boolean                        $deployment               = true,
  Enum['instance', 'container']  $type                     = 'instance',
  Boolean                        $data_migration           = false,
  String                         $basedir                  = '/var/www/udb3-search-service'
) inherits ::profiles {

  include profiles::apache
  include profiles::redis
  include profiles::elasticsearch

  if $deployment {
    include profiles::uitdatabank::geojson_data::deployment
    include profiles::uitdatabank::openaddress_data::deployment

    class { 'profiles::uitdatabank::search_api::deployment':
      type    => $type,
      require => [Class['profiles::redis'], Class['profiles::elasticsearch'], Class['profiles::uitdatabank::geojson_data::deployment'], Class['profiles::uitdatabank::openaddress_data::deployment']]
    }

    # New data (the package) always rebuilds the address index, a new search API image
    # only when its mapping changed. Each trigger refreshes its own exec.
    if $type == 'container' {
      class { 'profiles::uitdatabank::openaddress_data::index':
        require => Class['profiles::uitdatabank::search_api::deployment::container']
      }

      Class['profiles::uitdatabank::openaddress_data::deployment'] ~> Exec['uitdatabank-openaddress-data-index']
      Class['profiles::uitdatabank::search_api::deployment::container'] ~> Exec['uitdatabank-openaddress-data-index-if-schema-changed']

      class { 'profiles::uitdatabank::search_api::index_places':
        subscribe => Class['profiles::uitdatabank::search_api::deployment::container']
      }
    }

    if $data_migration {
      class { 'profiles::uitdatabank::search_api::data_migration':
        subscribe => [Class['profiles::uitdatabank::geojson_data::deployment'], Class['profiles::uitdatabank::search_api::deployment'], Class['profiles::uitdatabank::openaddress_data::deployment']]
      }
    }
  }

  $api_key_rewrites = [{
                        comment      => 'Capture apiKey from URL parameters',
                        rewrite_cond => '%{QUERY_STRING} (?:^|&)apiKey=([^&]+)',
                        rewrite_rule => '^ - [E=API_KEY:%1]'
                      }, {
                        comment      => 'Capture apiKey from X-Api-Key header',
                        rewrite_cond => '%{HTTP:X-Api-Key} ^.+',
                        rewrite_rule => '^ - [E=API_KEY:%{HTTP:X-Api-Key}]'
                      }, {
                        comment      => 'Capture clientId from URL parameters',
                        rewrite_cond => '%{QUERY_STRING} (?:^|&)clientId=([^&]+)',
                        rewrite_rule => '^ - [E=CLIENT_ID:%1]'
                      }, {
                        comment      => 'Capture clientId from X-Client-Id header',
                        rewrite_cond => '%{HTTP:X-Client-Id} ^.+',
                        rewrite_rule => '^ - [E=CLIENT_ID:%{HTTP:X-Client-Id}]'
                      }, {
                        comment      => 'Capture JWT token from Authorization header',
                        rewrite_cond => '%{HTTP:Authorization} "^Bearer (.+)"',
                        rewrite_rule => '^ - [E=JWT_TOKEN:%1]'
                      }]

  case $type {
    'container': {
      profiles::apache::vhost::reverse_proxy { "http://${servername}":
        destination         => 'http://127.0.0.1:8080/',
        serveraliases       => $serveraliases,
        access_log_format   => 'api_key_json',
        additional_rewrites => $api_key_rewrites,
      }
    }
    'instance': {
      profiles::apache::vhost::php_fpm { "http://${servername}":
        basedir              => $basedir,
        public_web_directory => 'web',
        serveraliases        => $serveraliases,
        access_log_format    => 'api_key_json',
        rewrites             => $api_key_rewrites,
      }
    }
  }

  if $elasticsearch_servername {
    profiles::apache::vhost::reverse_proxy { "http://${elasticsearch_servername}":
      destination => 'http://127.0.0.1:9200/'
    }
  }

  class { 'profiles::uitdatabank::search_api::logging':
    servername => $servername
  }

  # include ::profiles::uitdatabank::search_api::monitoring
  # include ::profiles::uitdatabank::search_api::metrics
  # include ::profiles::uitdatabank::search_api::backup
}
