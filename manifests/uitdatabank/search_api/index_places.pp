class profiles::uitdatabank::search_api::index_places (
  Integer $index_timeout_seconds = 3600
) inherits ::profiles {

  $config_dir = '/etc/uitdatabank-search-api'

  # Only builds a new location suggestions places index when the mapping changed
  exec { 'uitdatabank-search-api-index-places':
    command     => "/usr/bin/docker compose -f ${config_dir}/docker-compose.yml exec -T search-api php bin/app.php location-suggestions:index-places --skip-if-schema-unchanged",
    timeout     => $index_timeout_seconds,
    refreshonly => true
  }
}
