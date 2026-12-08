describe 'profiles::uitdatabank::openaddress_data::index' do
  include_examples 'operating system support'

  on_supported_os.each do |os, facts|
    context "on #{os}" do
      let(:facts) { facts }

      context "without parameters" do
        let(:params) { {} }

        it { is_expected.to compile.with_all_deps }

        it { is_expected.to contain_class('profiles::uitdatabank::openaddress_data::index').with(
          'index_timeout_seconds' => 3600
        ) }

        it { is_expected.to contain_exec('uitdatabank-openaddress-data-index').with(
          'command'     => '/usr/bin/docker compose -f /etc/uitdatabank-search-api/docker-compose.yml exec -T search-api php bin/app.php location-suggestions:index-openaddress',
          'timeout'     => 3600,
          'refreshonly' => true
        ) }

        it { is_expected.to contain_exec('uitdatabank-openaddress-data-index-if-schema-changed').with(
          'command'     => '/usr/bin/docker compose -f /etc/uitdatabank-search-api/docker-compose.yml exec -T search-api php bin/app.php location-suggestions:index-openaddress --skip-if-schema-unchanged',
          'timeout'     => 3600,
          'refreshonly' => true
        ) }

        it { is_expected.to contain_exec('uitdatabank-openaddress-data-index-if-schema-changed').that_requires('Exec[uitdatabank-openaddress-data-index]') }
      end

      context "with index_timeout_seconds => 7200" do
        let(:params) { {
          'index_timeout_seconds' => 7200
        } }

        it { is_expected.to contain_exec('uitdatabank-openaddress-data-index').with(
          'timeout' => 7200
        ) }

        it { is_expected.to contain_exec('uitdatabank-openaddress-data-index-if-schema-changed').with(
          'timeout' => 7200
        ) }
      end
    end
  end
end
