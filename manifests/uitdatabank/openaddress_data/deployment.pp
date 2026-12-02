class profiles::uitdatabank::openaddress_data::deployment (
  String           $version        = 'latest',
  String           $repository     = 'uitdatabank-openaddress-data'
) inherits ::profiles {

  realize Apt::Source[$repository]

  package { 'uitdatabank-openaddress-data':
    ensure  => $version,
    require => Apt::Source[$repository]
  }
}
