class profiles::uitdatabank::openaddress_data::index (
  Integer $index_timeout_seconds = 3600
) inherits ::profiles {

  $config_dir = '/etc/uitdatabank-search-api'
  $command    = "/usr/bin/docker compose -f ${config_dir}/docker-compose.yml exec -T search-api php bin/app.php location-suggestions:index-openaddress"

  # Builds a new location suggestions address index from the OpenAddress CSVs and
  # moves the alias to it. On failure the alias stays on the current index.
  exec { 'uitdatabank-openaddress-data-index':
    command     => $command,
    timeout     => $index_timeout_seconds,
    refreshonly => true
  }

  # Only builds a new address index when the mapping changed. Runs after the exec above,
  # so new data and a new mapping in the same run build the index once.
  exec { 'uitdatabank-openaddress-data-index-if-schema-changed':
    command     => "${command} --skip-if-schema-unchanged",
    timeout     => $index_timeout_seconds,
    refreshonly => true,
    require     => Exec['uitdatabank-openaddress-data-index']
  }
}
