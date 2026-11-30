define profiles::apache::vhost::basic (
  Variant[String, Array[String]] $serveraliases        = [],
  String                         $documentroot         = '/var/www/html',
  Variant[Hash, Array[Hash]]     $aliases              = [],
  Optional[String]               $virtual_documentroot = undef,
  String                         $access_log_format    = 'extended_json',
  Optional[String]               $certificate          = undef,
  Variant[Hash, Array[Hash]]     $directories          = [],
  Variant[Hash, Array[Hash]]     $rewrites             = [],
  Boolean                        $auth_openid_connect  = false,
  Boolean                        $ssl_proxyengine      = false
) {

  include ::profiles
  include ::profiles::firewall::rules
  include ::profiles::apache
  include ::profiles::certificates

  unless $title =~ Stdlib::Httpurl {
    fail("Defined resource type Profiles::Apache::Vhost::Basic[${title}] expects the title to be a valid HTTP URL")
  }

  $transport  = split($title, ':')[0]
  $servername = split($title, '/')[-1]
  $proxy_http = [$rewrites].flatten.reduce(false) |$proxy_flag_present, $rewrite| {
                  $rewrite_flags = $rewrite['rewrite_rule'].split(' ')[2][1,-2].split(',')
                  $proxy_flag    = 'P' in $rewrite_flags

                  $proxy_flag_present or $proxy_flag
                }


  $default_directories = [{ 'path' => $documentroot } + $profiles::apache::defaults::directories]

  if $transport == 'https' {
    unless $certificate {
      fail("Defined resource type Profiles::Apache::Vhost::Basic[${title}] expects a value for parameter certificate when using HTTPS")
    }

    $https    = true
    $port     = 443
    $ssl_cert = "/etc/ssl/certs/${certificate}.bundle.crt"
    $ssl_key  = "/etc/ssl/private/${certificate}.key"

    realize Profiles::Certificate[$certificate]
    realize Firewall['300 accept HTTPS traffic']

    Profiles::Certificate[$certificate] -> Apache::Vhost["${servername}_${port}"]
    Profiles::Certificate[$certificate] ~> Class['apache::service']
  } else {
    $https    = false
    $port     = 80
    $ssl_cert = undef
    $ssl_key  = undef

    realize Firewall['300 accept HTTP traffic']
  }

  if $proxy_http {
    include apache::mod::proxy_http
  }

  if $ssl_proxyengine {
    include apache::mod::ssl
  }

  if $auth_openid_connect {
    include apache::mod::authn_core

    $openid_connect_directories     = [{
                                        'path'      => '/',
                                        'provider'  => 'location',
                                        'auth_type' => 'openid-connect',
                                        'require'   => 'valid-user'
                                      }]
    $openid_connect_forward_headers = $facts['os']['release']['major'] ? {
                                        '20.04' => {},
                                        default => { 'XForwardedHeaders' => 'X-Forwarded-Host X-Forwarded-Port X-Forwarded-Proto' }
                                      }
    $openid_connect_settings        = {
                                        'ProviderMetadataURL'      => lookup('data::openid::provider_metadata_url', Optional[String], 'first', undef),
                                        'ClientID'                 => lookup('data::openid::client_id', Optional[String], 'first', undef),
                                        'ClientSecret'             => lookup('data::openid::client_secret', Optional[String], 'first', undef),
                                        'RedirectURI'              => "https://${servername}/redirect_uri",
                                        'CryptoPassphrase'         => stdlib::fqdn_rand_string(32, 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789'),
                                        'SessionInactivityTimeout' => 43200,
                                        'SessionMaxDuration'       => 43200
                                       } + $openid_connect_forward_headers
  } else {
    $openid_connect_directories = []
    $openid_connect_settings    = {}
  }

  apache::vhost { "${servername}_${port}":
    servername         => $servername,
    serveraliases      => [$serveraliases].flatten,
    port               => $port,
    ssl                => $https,
    ssl_cert           => $ssl_cert,
    ssl_key            => $ssl_key,
    docroot            => $documentroot,
    virtual_docroot    => $virtual_documentroot ? {
                            undef   => false,
                            default => $virtual_documentroot
                          },
    manage_docroot     => false,
    aliases            => [$aliases].flatten,
    auth_oidc          => $auth_openid_connect,
    oidc_settings      => $openid_connect_settings,
    request_headers    => $profiles::apache::defaults::request_headers + [
                            "setifempty X-Forwarded-Port \"${port}\"",
                            "setifempty X-Forwarded-Proto \"${transport}\""
                          ],
    access_log_format  => $access_log_format,
    access_log_env_var => '!nolog',
    rewrites           => [$rewrites].flatten,
    setenvif           => $profiles::apache::defaults::setenvif,
    directories        => $openid_connect_directories + $default_directories + [$directories].flatten,
    ssl_proxyengine    => $ssl_proxyengine
  }
}
