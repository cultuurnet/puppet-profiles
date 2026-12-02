class profiles::apt::repositories {

  contain ::profiles::apt::keys

  Apt::Source {
    require => Class['profiles::apt::keys'],
    include => {
      'deb' => true,
      'src' => false
    }
  }

  $codename = $facts['os']['distro']['codename']
  $arch     = $facts['os']['architecture'] ? {
    'amd64'   => 'amd64',
    'aarch64' => 'arm64'
  }

  # Ubuntu OS repositories
  case $facts['os']['release']['major'] {
    '20.04': {
      apt::source { $codename:
        location => "https://apt-mirror.publiq.be/${codename}-${arch}-${environment}",
        release  => $codename,
        repos    => 'main'
      }

      apt::source { "${codename}-updates":
        location => "https://apt-mirror.publiq.be/${codename}-updates-${arch}-${environment}",
        release  => "${codename}-updates",
        repos    => 'main'
      }

      apt::source { "${codename}-security":
        location => "https://apt-mirror.publiq.be/${codename}-security-${arch}-${environment}",
        release  => "${codename}-security",
        repos    => 'main'
      }

      if $codename == 'focal' {
        apt::source { 'focal-esm-infra':
          location => "https://apt-mirror.publiq.be/focal-esm-infra-${environment}",
          release  => 'focal',
          repos    => 'main'
        }
      }

      apt::source { "${codename}-backports":
        location => "https://apt-mirror.publiq.be/${codename}-backports-${arch}-${environment}",
        release  => "${codename}-backports",
        repos    => 'main'
      }
    }
    default: {
      apt::source { $codename:
        location => "https://apt-mirror.publiq.be/${codename}-${arch}-${environment}",
        release  => $codename,
        repos    => 'main'
      }

      apt::source { "${codename}-updates":
        location => "https://apt-mirror.publiq.be/${codename}-updates-${arch}-${environment}",
        release  => $codename,
        repos    => 'main'
      }

      apt::source { "${codename}-security":
        location => "https://apt-mirror.publiq.be/${codename}-security-${arch}-${environment}",
        release  => $codename,
        repos    => 'main'
      }

      apt::source { "${codename}-backports":
        location => "https://apt-mirror.publiq.be/${codename}-backports-${arch}-${environment}",
        release  => $codename,
        repos    => 'main'
      }
    }
  }

  # Tool repositories
  @apt::source { 'aptly':
    location => 'http://repo.aptly.info',
    release  => 'squeeze',
    repos    => 'main'
  }

  @apt::source { 'publiq-tools':
    location => "https://apt.publiq.be/publiq-tools-${codename}-${environment}",
    release  => $codename,
    repos    => 'main'
  }

  # Mirrors
  if $codename != 'focal' {
    ['updates', 'security'].each |$pocket| {
      @apt::source { "uitpas-${codename}-${pocket}":
        location     => "https://apt-mirror.publiq.be/uitpas-${codename}-${pocket}-${arch}-${environment}",
        release      => $codename,
        architecture => $arch,
        repos        => 'main'
      }
    }
  }

  @apt::source { 'docker':
    location     => "https://apt-mirror.publiq.be/docker-${codename}-${environment}",
    release      => $codename,
    architecture => $arch,
    repos        => 'stable'
  }

  @apt::source { 'elastic-5.x':
    location => "https://apt-mirror.publiq.be/elastic-5.x-${environment}",
    release  => 'stable',
    repos    => 'main'
  }

  @apt::source { 'elastic-8.x':
    location     => "https://apt-mirror.publiq.be/elastic-8.x-${environment}",
    release      => 'stable',
    architecture => $arch,
    repos        => 'main'
  }

  @apt::source { 'newrelic':
    location     => "https://apt-mirror.publiq.be/newrelic-${environment}",
    release      => 'newrelic',
    architecture => $arch,
    repos        => 'non-free'
  }

  @apt::source { 'newrelic-infra':
    location     => "https://apt-mirror.publiq.be/newrelic-infra-${codename}-${environment}",
    release      => $codename,
    architecture => $arch,
    repos        => 'main'
  }

  @apt::source { 'nodejs-16':
    location     => "https://apt-mirror.publiq.be/nodejs-16-${environment}",
    release      => 'nodistro',
    architecture => $arch,
    repos        => 'main'
  }

  @apt::source { 'nodejs-18':
    location     => "https://apt-mirror.publiq.be/nodejs-18-${environment}",
    release      => 'nodistro',
    architecture => $arch,
    repos        => 'main'
  }

  @apt::source { 'nodejs-20':
    location     => "https://apt-mirror.publiq.be/nodejs-20-${environment}",
    release      => 'nodistro',
    architecture => $arch,
    repos        => 'main'
  }

  @apt::source { 'nodejs-22':
    location     => "https://apt-mirror.publiq.be/nodejs-22-${environment}",
    release      => 'nodistro',
    architecture => $arch,
    repos        => 'main'
  }

  @apt::source { 'php':
    location     => "https://apt-mirror.publiq.be/php-${codename}-${environment}",
    release      => $codename,
    architecture => $arch,
    repos        => 'main'
  }

  @apt::source { 'hashicorp':
    location     => "https://apt-mirror.publiq.be/hashicorp-${codename}-${environment}",
    release      => $codename,
    architecture => $arch,
    repos        => 'main'
  }

  @apt::source { 'openvox':
    location     => "https://apt-mirror.publiq.be/openvox-${codename}-${environment}",
    release      => $codename,
    architecture => $arch,
    repos        => 'main'
  }

  unless $facts['os']['release']['major'] == '20.04' {
    @apt::source { 'mysql-8.4':
      location     => "https://apt-mirror.publiq.be/mysql-8.4-${codename}-${environment}",
      release      => $codename,
      architecture => $arch,
      repos        => 'mysql-8.4-lts'
    }
  }

  if $codename == 'noble' {
    $mongodb_repo_version = lookup('profiles::mongodb::repo_version', String, 'first', '8.0')

    @apt::source { "mongodb-org-${mongodb_repo_version}-noble":
      location     => "https://apt-mirror.publiq.be/mongodb-org-${mongodb_repo_version}-noble-${environment}",
      release      => $codename,
      architecture => $arch,
      repos        => 'multiverse'
    }
  }

  if $facts['os']['release']['major'] == '20.04' {
    @apt::source { 'postgresql':
      location     => "https://apt-mirror.publiq.be/postgresql-${codename}-${environment}",
      release      => $codename,
      architecture => $arch,
      repos        => 'main'
    }
  }

  # Project repositories
  @apt::source { 'uit-mail-subscriptions':
    location => "https://apt.publiq.be/uit-mail-subscriptions-${environment}",
    release  => $codename,
    repos    => 'main'
  }

  @apt::source { 'uit-notifications':
    location => "https://apt.publiq.be/uit-notifications-${environment}",
    release  => $codename,
    repos    => 'main'
  }

  @apt::source { 'uit-frontend':
    location => "https://apt.publiq.be/uit-frontend-${environment}",
    release  => $codename,
    repos    => 'main'
  }

  @apt::source { 'uit-api':
    location => "https://apt.publiq.be/uit-api-${environment}",
    release  => $codename,
    repos    => 'main'
  }

  @apt::source { 'uit-cms':
    location => "https://apt.publiq.be/uit-cms-${environment}",
    release  => $codename,
    repos    => 'main'
  }

  @apt::source { 'uitid-frontend':
    location => "https://apt.publiq.be/uitid-frontend-${environment}",
    release  => $codename,
    repos    => 'main'
  }

  @apt::source { 'uitid-api':
    location => "https://apt.publiq.be/uitid-api-${environment}",
    release  => $codename,
    repos    => 'main'
  }

  @apt::source { 'widgetbeheer-frontend':
    location => "https://apt.publiq.be/widgetbeheer-frontend-${environment}",
    release  => $codename,
    repos    => 'main'
  }

  @apt::source { 'projectaanvraag-api':
    location => "https://apt.publiq.be/projectaanvraag-api-${environment}",
    release  => $codename,
    repos    => 'main'
  }

  @apt::source { 'uitpas-website-api':
    location => "https://apt.publiq.be/uitpas-website-api-${environment}",
    release  => $codename,
    repos    => 'main'
  }

  @apt::source { 'uitpas-api':
    location => "https://apt.publiq.be/uitpas-api-${environment}",
    release  => $codename,
    repos    => 'main'
  }
  @apt::source { 'uitpas-api-payara7':
    location => "https://apt.publiq.be/uitpas-api-payara7-${environment}",
    release  => $codename,
    repos    => 'main'
  }
  @apt::source { 'uitpas-soap':
    location => "https://apt.publiq.be/uitpas-soap-${environment}",
    release  => $codename,
    repos    => 'main'
  }
  @apt::source { 'uitpas-segmentatie':
    location => "https://apt.publiq.be/uitpas-segmentatie-${environment}",
    release  => $codename,
    repos    => 'main'
  }
  @apt::source { 'uitid-mailing':
    location => "https://apt.publiq.be/uitid-mailing-${environment}",
    release  => $codename,
    repos    => 'main'
  }
  @apt::source { 'uitpas-website-frontend':
    location => "https://apt.publiq.be/uitpas-website-frontend-${environment}",
    release  => $codename,
    repos    => 'main'
  }

  @apt::source { 'uitpas-balie-frontend':
    location => "https://apt.publiq.be/uitpas-balie-frontend-${environment}",
    release  => $codename,
    repos    => 'main'
  }

  @apt::source { 'uitpas-balie-api':
    location => "https://apt.publiq.be/uitpas-balie-api-${environment}",
    release  => $codename,
    repos    => 'main'
  }

  @apt::source { 'uitpas-balie':
    location => "https://apt.publiq.be/uitpas-balie-${environment}",
    release  => $codename,
    repos    => 'main'
  }

  @apt::source { 'uitpas-cid-web':
    location => "https://apt.publiq.be/uitpas-cid-web-${environment}",
    release  => $codename,
    repos    => 'main'
  }

  @apt::source { 'uitpas-groepspas':
    location => "https://apt.publiq.be/uitpas-groepspas-${environment}",
    release  => $codename,
    repos    => 'main'
  }

  @apt::source { 'uitdatabank-angular-app':
    location => "https://apt.publiq.be/uitdatabank-angular-app-${environment}",
    release  => $codename,
    repos    => 'main'
  }

  @apt::source { 'uitdatabank-search-api':
    location => "https://apt.publiq.be/uitdatabank-search-api-${environment}",
    release  => $codename,
    repos    => 'main'
  }

  @apt::source { 'uitdatabank-geojson-data':
    location => "https://apt.publiq.be/uitdatabank-geojson-data-${environment}",
    release  => $codename,
    repos    => 'main'
  }

  @apt::source { 'uitdatabank-openaddress-data':
    location => "https://apt.publiq.be/uitdatabank-openaddress-data-${environment}",
    release  => $codename,
    repos    => 'main'
  }

  @apt::source { 'uitdatabank-frontend':
    location => "https://apt.publiq.be/uitdatabank-frontend-${environment}",
    release  => $codename,
    repos    => 'main'
  }

  @apt::source { 'uitdatabank-jwt-provider':
    location => "https://apt.publiq.be/uitdatabank-jwt-provider-${environment}",
    release  => $codename,
    repos    => 'main'
  }

  @apt::source { 'uitdatabank-entry-api':
    location => "https://apt.publiq.be/uitdatabank-entry-api-${environment}",
    release  => $codename,
    repos    => 'main'
  }

  @apt::source { 'uitdatabank-websocket-server':
    location => "https://apt.publiq.be/uitdatabank-websocket-server-${environment}",
    release  => $codename,
    repos    => 'main'
  }

  @apt::source { 'uitdatabank-articlelinker':
    location => "https://apt.publiq.be/uitdatabank-articlelinker-${environment}",
    release  => $codename,
    repos    => 'main'
  }

  @apt::source { 'publiq-versions':
    location => "https://apt.publiq.be/publiq-versions-${environment}",
    release  => $codename,
    repos    => 'main'
  }

  @apt::source { 'publiq-infrastructure':
    location => "https://apt.publiq.be/publiq-infrastructure-${environment}",
    release  => $codename,
    repos    => 'main'
  }

  @apt::source { 'publiq-infrastructure-legacy':
    location => "https://apt.publiq.be/publiq-infrastructure-legacy-${environment}",
    release  => $codename,
    repos    => 'main'
  }

  @apt::source { 'publiq-appconfig':
    location => "https://apt.publiq.be/publiq-appconfig-${environment}",
    release  => $codename,
    repos    => 'main'
  }

  @apt::source { 'publiq-jenkins':
    location => "https://apt.publiq.be/publiq-jenkins-${environment}",
    release  => $codename,
    repos    => 'main'
  }

  @apt::source { 'museumpas-website':
    location => "https://apt.publiq.be/museumpas-website-${environment}",
    release  => $codename,
    repos    => 'main'
  }

  @apt::source { 'museumpas-website-2026':
    location => "https://apt.publiq.be/museumpas-website-2026-${environment}",
    release  => $codename,
    repos    => 'main',
  }

  @apt::source { 'museumpas-partner-website':
    location => "https://apt.publiq.be/museumpas-partner-website-${environment}",
    release  => $codename,
    repos    => 'main'
  }

  @apt::source { 'platform-api':
    location => "https://apt.publiq.be/platform-api-${environment}",
    release  => $codename,
    repos    => 'main'
  }

}
