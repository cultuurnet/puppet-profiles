class profiles::uitdatabank::geojson_data::deployment (
  String           $version        = 'latest',
  String           $repository     = 'uitdatabank-geojson-data'
) inherits ::profiles {

  realize Apt::Source[$repository]

  package { 'uitdatabank-geojson-data':
    ensure  => $version,
    require => Apt::Source[$repository]
  }
}
