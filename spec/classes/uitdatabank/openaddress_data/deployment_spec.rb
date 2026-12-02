describe 'profiles::uitdatabank::openaddress_data::deployment' do
  include_examples 'operating system support'

  on_supported_os.each do |os, facts|
    context "on #{os}" do
      let(:facts) { facts }

      context "without parameters" do
        let(:params) { {} }

        it { is_expected.to compile.with_all_deps }

        it { is_expected.to contain_class('profiles::uitdatabank::openaddress_data::deployment').with(
          'version'        => 'latest',
          'repository'     => 'uitdatabank-openaddress-data'
        ) }

        it { is_expected.to contain_apt__source('uitdatabank-openaddress-data') }

        it { is_expected.to contain_package('uitdatabank-openaddress-data').with( 'ensure' => 'latest') }
        it { is_expected.to contain_package('uitdatabank-openaddress-data').that_requires('Apt::Source[uitdatabank-openaddress-data]') }
      end

      context "with version => 1.2.3 and repository => foo" do
        let(:params) { {
          'version'        => '1.2.3',
          'repository'     => 'foo'
        } }

        context "with repository foo defined" do
          let(:pre_condition) { [
            '@apt::source { "foo": location => "http://localhost", release => "focal", repos => "main" }',
          ] }

          it { is_expected.to contain_apt__source('foo') }

          it { is_expected.to contain_package('uitdatabank-openaddress-data').with(
            'ensure' => '1.2.3'
          ) }

          it { is_expected.to contain_package('uitdatabank-openaddress-data').that_requires('Apt::Source[foo]') }
        end
      end
    end
  end
end
