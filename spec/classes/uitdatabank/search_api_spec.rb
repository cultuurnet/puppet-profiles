describe 'profiles::uitdatabank::search_api' do
  include_examples 'operating system support'

  on_supported_os.each do |os, facts|
    context "on #{os}" do
      let(:facts) { facts }

      context 'with servername => baz.example.com' do
        let(:params) { {
          'servername' => 'baz.example.com'
        } }

        context 'with hieradata' do
          let(:hiera_config) { 'spec/support/hiera/common.yaml' }

          it { is_expected.to compile.with_all_deps }

          it { is_expected.to contain_class('profiles::uitdatabank::search_api').with(
            'servername'               => 'baz.example.com',
            'serveraliases'            => [],
            'elasticsearch_servername' => nil,
            'deployment'               => true,
            'type'                     => 'instance',
            'data_migration'           => false,
            'basedir'                  => '/var/www/udb3-search-service'
          ) }

          it { is_expected.to contain_class('profiles::elasticsearch') }
          it { is_expected.to contain_class('profiles::apache') }
          it { is_expected.to contain_class('profiles::php') }
          it { is_expected.to contain_class('profiles::redis') }

          it { is_expected.to contain_profiles__apache__vhost__php_fpm('http://baz.example.com').with(
            'basedir'              => '/var/www/udb3-search-service',
            'public_web_directory' => 'web',
            'serveraliases'        => [],
            'access_log_format'    => 'api_key_json',
            'rewrites'             => [{
                                        'comment'      => 'Capture apiKey from URL parameters',
                                        'rewrite_cond' => '%{QUERY_STRING} (?:^|&)apiKey=([^&]+)',
                                        'rewrite_rule' => '^ - [E=API_KEY:%1]'
                                      }, {
                                        'comment'      => 'Capture apiKey from X-Api-Key header',
                                        'rewrite_cond' => '%{HTTP:X-Api-Key} ^.+',
                                        'rewrite_rule' => '^ - [E=API_KEY:%{HTTP:X-Api-Key}]'
                                      }, {
                                        'comment'      => 'Capture clientId from URL parameters',
                                        'rewrite_cond' => '%{QUERY_STRING} (?:^|&)clientId=([^&]+)',
                                        'rewrite_rule' => '^ - [E=CLIENT_ID:%1]'
                                      }, {
                                        'comment'      => 'Capture clientId from X-Client-Id header',
                                        'rewrite_cond' => '%{HTTP:X-Client-Id} ^.+',
                                        'rewrite_rule' => '^ - [E=CLIENT_ID:%{HTTP:X-Client-Id}]'
                                      }, {
                                        'comment'      => 'Capture JWT token from Authorization header',
                                        'rewrite_cond' => '%{HTTP:Authorization} "^Bearer (.+)"',
                                        'rewrite_rule' => '^ - [E=JWT_TOKEN:%1]'
                                      }]
          ) }

          it { is_expected.to contain_class('profiles::uitdatabank::geojson_data::deployment') }
          it { is_expected.to contain_class('profiles::uitdatabank::openaddress_data::deployment') }

          it { is_expected.to contain_class('profiles::uitdatabank::search_api::deployment').with(
            'type' => 'instance'
          ) }

          it { is_expected.to contain_class('profiles::uitdatabank::search_api::logging').with(
            'servername' => 'baz.example.com'
          ) }

          it { is_expected.not_to contain_class('profiles::uitdatabank::search_api::data_migration') }
          it { is_expected.not_to contain_class('profiles::uitdatabank::openaddress_data::index') }
          it { is_expected.not_to contain_class('profiles::uitdatabank::search_api::index_places') }

          it { is_expected.to contain_class('profiles::uitdatabank::search_api::deployment').that_requires('Class[profiles::uitdatabank::geojson_data::deployment]') }
          it { is_expected.to contain_class('profiles::uitdatabank::search_api::deployment').that_requires('Class[profiles::uitdatabank::openaddress_data::deployment]') }
          it { is_expected.to contain_class('profiles::uitdatabank::search_api::deployment').that_requires('Class[profiles::elasticsearch]') }
          it { is_expected.to contain_class('profiles::uitdatabank::search_api::deployment').that_requires('Class[profiles::redis]') }
        end

        context 'without hieradata' do
          let(:hiera_config) { 'spec/support/hiera/empty.yaml' }

          it { expect { catalogue }.to raise_error(Puppet::ParseError, /expects a value for parameter 'config_source'/) }
          it { expect { catalogue }.to raise_error(Puppet::ParseError, /expects a value for parameter 'pubkey_keycloak_source'/) }
        end
      end

      context 'with servername => baz.example.com and type => container' do
        let(:params) { {
          'servername' => 'baz.example.com',
          'type'       => 'container',
          'deployment' => false
        } }

        context 'with hieradata' do
          let(:hiera_config) { 'spec/support/hiera/common.yaml' }

          it { is_expected.to compile.with_all_deps }

          it { is_expected.not_to contain_class('profiles::uitdatabank::search_api::deployment') }

          it { is_expected.to contain_profiles__apache__vhost__reverse_proxy('http://baz.example.com').with(
            'destination'       => 'http://127.0.0.1:8080/',
            'serveraliases'     => [],
            'access_log_format' => 'api_key_json'
          ) }

          it { is_expected.to contain_profiles__apache__vhost__reverse_proxy('http://baz.example.com').with_additional_rewrites(
            [{
              'comment'      => 'Capture apiKey from URL parameters',
              'rewrite_cond' => '%{QUERY_STRING} (?:^|&)apiKey=([^&]+)',
              'rewrite_rule' => '^ - [E=API_KEY:%1]'
            }, {
              'comment'      => 'Capture apiKey from X-Api-Key header',
              'rewrite_cond' => '%{HTTP:X-Api-Key} ^.+',
              'rewrite_rule' => '^ - [E=API_KEY:%{HTTP:X-Api-Key}]'
            }, {
              'comment'      => 'Capture clientId from URL parameters',
              'rewrite_cond' => '%{QUERY_STRING} (?:^|&)clientId=([^&]+)',
              'rewrite_rule' => '^ - [E=CLIENT_ID:%1]'
            }, {
              'comment'      => 'Capture clientId from X-Client-Id header',
              'rewrite_cond' => '%{HTTP:X-Client-Id} ^.+',
              'rewrite_rule' => '^ - [E=CLIENT_ID:%{HTTP:X-Client-Id}]'
            }, {
              'comment'      => 'Capture JWT token from Authorization header',
              'rewrite_cond' => '%{HTTP:Authorization} "^Bearer (.+)"',
              'rewrite_rule' => '^ - [E=JWT_TOKEN:%1]'
            }]
          ) }

          it { is_expected.not_to contain_profiles__apache__vhost__php_fpm('http://baz.example.com') }
        end
      end

      context 'with servername => baz.example.com and basedir => /var/www/html' do
        let(:params) { {
          'servername' => 'baz.example.com',
          'basedir'    => '/var/www/html'
        } }

        context 'with hieradata' do
          let(:hiera_config) { 'spec/support/hiera/common.yaml' }

          it { is_expected.to compile.with_all_deps }

          it { is_expected.to contain_profiles__apache__vhost__php_fpm('http://baz.example.com').with(
            'basedir' => '/var/www/html'
          ) }
        end
      end

      context "with servername => foo.example.com, serveraliases => [alias1.example.com, alias2.example.com], type => container, elasticsearch_servername => es.example.com and data_migration => true" do
        let(:params) { {
          'servername'               => 'foo.example.com',
          'serveraliases'            => ['alias1.example.com', 'alias2.example.com'],
          'type'                     => 'container',
          'elasticsearch_servername' => 'es.example.com',
          'data_migration'           => true
        } }

        context 'with hieradata' do
          let(:hiera_config) { 'spec/support/hiera/common.yaml' }

          context 'with a docker image version tag available' do
            let(:pre_condition) { 'function ecr_docker_image_version_tag($parameter1, $parameter2) { return "2026.10.07.000000" }' }

            it { is_expected.to contain_class('profiles::uitdatabank::search_api::deployment').with(
              'type' => 'container'
            ) }

            it { is_expected.to contain_profiles__apache__vhost__reverse_proxy('http://foo.example.com').with_additional_rewrites(
              [{
                'comment'      => 'Capture apiKey from URL parameters',
                'rewrite_cond' => '%{QUERY_STRING} (?:^|&)apiKey=([^&]+)',
                'rewrite_rule' => '^ - [E=API_KEY:%1]'
              }, {
                'comment'      => 'Capture apiKey from X-Api-Key header',
                'rewrite_cond' => '%{HTTP:X-Api-Key} ^.+',
                'rewrite_rule' => '^ - [E=API_KEY:%{HTTP:X-Api-Key}]'
              }, {
                'comment'      => 'Capture clientId from URL parameters',
                'rewrite_cond' => '%{QUERY_STRING} (?:^|&)clientId=([^&]+)',
                'rewrite_rule' => '^ - [E=CLIENT_ID:%1]'
              }, {
                'comment'      => 'Capture clientId from X-Client-Id header',
                'rewrite_cond' => '%{HTTP:X-Client-Id} ^.+',
                'rewrite_rule' => '^ - [E=CLIENT_ID:%{HTTP:X-Client-Id}]'
              }, {
                'comment'      => 'Capture JWT token from Authorization header',
                'rewrite_cond' => '%{HTTP:Authorization} "^Bearer (.+)"',
                'rewrite_rule' => '^ - [E=JWT_TOKEN:%1]'
              }]
            ) }

            it { is_expected.to contain_profiles__apache__vhost__reverse_proxy('http://es.example.com').with(
              'destination' => 'http://127.0.0.1:9200/'
            ) }

            it { is_expected.to contain_class('profiles::uitdatabank::search_api::logging').with(
              'servername' => 'foo.example.com'
            ) }

            it { is_expected.to contain_class('profiles::uitdatabank::search_api::data_migration') }

            it { is_expected.to contain_class('profiles::uitdatabank::search_api::data_migration').that_subscribes_to('Class[profiles::uitdatabank::search_api::deployment]') }
            it { is_expected.to contain_class('profiles::uitdatabank::search_api::data_migration').that_subscribes_to('Class[profiles::uitdatabank::geojson_data::deployment]') }
            it { is_expected.to contain_class('profiles::uitdatabank::search_api::data_migration').that_subscribes_to('Class[profiles::uitdatabank::openaddress_data::deployment]') }

            it { is_expected.to contain_class('profiles::uitdatabank::openaddress_data::index') }

            it { is_expected.to contain_class('profiles::uitdatabank::openaddress_data::index').that_requires('Class[profiles::uitdatabank::search_api::deployment::container]') }
            it { is_expected.to contain_exec('uitdatabank-openaddress-data-index').that_subscribes_to('Class[profiles::uitdatabank::openaddress_data::deployment]') }
            it { is_expected.to contain_exec('uitdatabank-openaddress-data-index-if-schema-changed').that_subscribes_to('Class[profiles::uitdatabank::search_api::deployment::container]') }

            it { is_expected.to contain_class('profiles::uitdatabank::search_api::index_places').that_subscribes_to('Class[profiles::uitdatabank::search_api::deployment::container]') }
          end
        end
      end

      context 'without parameters' do
        let(:params) { {} }

        it { expect { catalogue }.to raise_error(Puppet::ParseError, /expects a value for parameter 'servername'/) }
      end
    end
  end
end
