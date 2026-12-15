describe 'profiles::jenkins::controller::configuration' do
  include_examples 'operating system support'

  on_supported_os.each do |os, facts|
    context "on #{os}" do
      let(:facts) { facts }

      context 'on node foo.example.com' do
        let(:node) { 'foo.example.com' }

        context 'in the production environment' do
          let(:environment) { 'production' }

          context 'with url => https://jenkins.foobar.com/ and admin_password => passw0rd' do
            let(:params) { {
              'url'            => 'https://jenkins.foobar.com/',
              'admin_password' => 'passw0rd'
            } }

            context 'with hieradata' do
              let(:hiera_config) { 'spec/support/hiera/common.yaml' }

              it { is_expected.to compile.with_all_deps }

              it { is_expected.to contain_class('profiles::jenkins::controller::configuration').with(
                'url'                       => 'https://jenkins.foobar.com/',
                'admin_password'            => 'passw0rd',
                'mfa'                       => false,
                'role_based_authorization'  => false,
                'timestamps'                => false,
                'output_colormap'           => 'xterm',
                'max_concurrent_builds'     => 1,
                'docker_registry_url'       => nil,
                'kubernetes_jnlp_image'     => nil,
                'kubernetes_credentials_id' => nil,
                'private_key'               => nil,
                'credentials'               => [],
                'github_hook_url'           => '',
                'github_servers'            => [],
                'global_libraries'          => [],
                'pipelines'                 => [],
                'views'                     => [],
                'users'                     => [],
                'puppetdb_url'              => 'http://localhost:8081'
              ) }

              it { is_expected.to contain_profiles__jenkins__plugin('configuration-as-code').with(
                'ensure'        => 'present',
                'restart'       => false,
                'configuration' => {
                                     'url'            => 'https://jenkins.foobar.com/',
                                     'admin_password' => 'passw0rd',
                                     'views'          => []
                                   }
              ) }

              it { is_expected.to contain_profiles__jenkins__plugin('openmfa').with(
                'ensure'  => 'absent',
                'restart' => false
              ) }

              it { is_expected.to contain_profiles__jenkins__plugin('git').with(
                'ensure'        => 'present',
                'restart'       => false,
                'configuration' => {
                                     'user_name'  => 'publiq Jenkins',
                                     'user_email' => 'jenkins@publiq.be'
                                   }
              ) }

              it { is_expected.to contain_profiles__jenkins__plugin('timestamper').with(
                'ensure'        => 'absent',
                'restart'       => false
              ) }

              it { is_expected.to contain_profiles__jenkins__plugin('ansicolor').with(
                'ensure'        => 'present',
                'restart'       => false,
                'configuration' => { 'colormap_name' => 'xterm' }
              ) }

              it { is_expected.to contain_profiles__jenkins__plugin('git-client').with(
                'ensure'        => 'present',
                'restart'       => false,
                'configuration' => { 'hostkey_verification_strategy' => 'noHostKeyVerificationStrategy' }
              ) }

              it { is_expected.to contain_profiles__jenkins__plugin('github').with(
                'ensure'        => 'present',
                'restart'       => false,
                'configuration' => []
              ) }

              it { is_expected.to contain_profiles__jenkins__plugin('swarm').with(
                'ensure'        => 'present',
                'restart'       => false,
                'configuration' => nil
              ) }

              it { is_expected.to contain_profiles__jenkins__plugin('mailer').with(
                'ensure'        => 'present',
                'restart'       => false,
                'configuration' => nil
              ) }

              it { is_expected.to contain_profiles__jenkins__plugin('email-ext').with(
                'ensure'        => 'present',
                'restart'       => false,
                'configuration' => nil
              ) }

              it { is_expected.to contain_profiles__jenkins__plugin('copyartifact').with(
                'ensure'        => 'present',
                'restart'       => false,
                'configuration' => nil
              ) }

              it { is_expected.to contain_profiles__jenkins__plugin('ws-cleanup').with(
                'ensure'        => 'present',
                'restart'       => false,
                'configuration' => nil
              ) }

              it { is_expected.to contain_profiles__jenkins__plugin('slack').with(
                'ensure'        => 'present',
                'restart'       => false,
                'configuration' => nil
              ) }

              it { is_expected.to contain_profiles__jenkins__plugin('workflow-aggregator').with(
                'ensure'        => 'present',
                'restart'       => false,
                'configuration' => nil
              ) }

              it { is_expected.to contain_profiles__jenkins__plugin('pipeline-utility-steps').with(
                'ensure'        => 'present',
                'restart'       => false,
                'configuration' => nil
              ) }

              it { is_expected.to contain_profiles__jenkins__plugin('ssh-steps').with(
                'ensure'        => 'present',
                'restart'       => false,
                'configuration' => nil
              ) }

              it { is_expected.to contain_profiles__jenkins__plugin('blueocean').with(
                'ensure'        => 'present',
                'restart'       => false,
                'configuration' => nil
              ) }

              it { is_expected.to contain_profiles__jenkins__plugin('uno-choice').with(
                'ensure'        => 'present',
                'restart'       => false,
                'configuration' => nil
              ) }

              it { is_expected.to contain_profiles__jenkins__plugin('parameterized-scheduler').with(
                'ensure'        => 'present',
                'restart'       => false,
                'configuration' => nil
              ) }

              it { is_expected.to contain_profiles__jenkins__plugin('plain-credentials').with(
                'ensure'        => 'present',
                'restart'       => false,
                'configuration' => []
              ) }

              it { is_expected.to contain_profiles__jenkins__plugin('ssh-credentials').with(
                'ensure'        => 'present',
                'restart'       => false,
                'configuration' => []
              ) }

              it { is_expected.to contain_profiles__jenkins__plugin('aws-credentials').with(
                'ensure'        => 'present',
                'restart'       => false,
                'configuration' => []
              ) }

              it { is_expected.to contain_profiles__jenkins__plugin('pipeline-groovy-lib').with(
                'ensure'        => 'present',
                'restart'       => false,
                'configuration' => []
              ) }

              it { is_expected.to contain_profiles__jenkins__plugin('job-dsl').with(
                'ensure'        => 'present',
                'restart'       => false,
                'configuration' => {
                                     'admin_password'    => 'passw0rd',
                                     'concurrent_builds' => false,
                                     'pipelines'         => []
                                   }
              ) }

              it { is_expected.to contain_profiles__jenkins__plugin('docker-workflow').with(
                'ensure'        => 'present',
                'restart'       => false,
                'configuration' => {
                                     'docker_label'        => 'docker',
                                     'docker_registry_url' => nil
                                   }
              ) }

              it { is_expected.to contain_profiles__jenkins__plugin('pipeline-stage-view').with(
                'ensure'        => 'present',
                'restart'       => false,
                'configuration' => nil
              ) }

              it { is_expected.to contain_profiles__jenkins__plugin('build-token-root').with(
                'ensure'        => 'present',
                'restart'       => false,
                'configuration' => nil
              ) }

              it { is_expected.to contain_profiles__jenkins__plugin('github-branch-source').with(
                'ensure'        => 'present',
                'restart'       => false,
                'configuration' => []
              ) }

              it { is_expected.to contain_profiles__jenkins__plugin('role-strategy').with(
                'ensure'  => 'present',
                'restart' => false
              ) }

              it { is_expected.to contain_profiles__jenkins__plugin('throttle-concurrents').with(
                'ensure'        => 'present',
                'restart'       => false,
                'configuration' => { 'max_concurrent_builds' => 1 }
              ) }

              it { is_expected.to contain_profiles__jenkins__plugin('junit-attachments').with(
                'ensure'        => 'present',
                'restart'       => false,
                'configuration' => nil
              ) }

              it { is_expected.to contain_profiles__jenkins__plugin('kubernetes').with(
                'ensure'        => 'present',
                'restart'       => false,
                'configuration' => {
                                     'jnlp_image' => nil
                                   }
              ) }

              it { is_expected.not_to contain_file('/var/lib/jenkins/.kube') }
              it { is_expected.not_to contain_file('/var/lib/jenkins/.kube/config') }

              it { is_expected.to_not contain_file('jenkins users') }

              it { is_expected.to contain_profiles__puppet__puppetdb__cli('jenkins').with(
                'certificate_name' => 'jenkins-controller-production-1TxI7LtB',
                'server_urls'      => 'http://localhost:8081'
              ) }

              it { is_expected.to contain_class('profiles::jenkins::controller::configuration::private_key').with(
                'key' => nil
              ) }

              it { is_expected.to contain_class('profiles::jenkins::controller::configuration::reload') }
              it { is_expected.to contain_class('profiles::jenkins::cli::credentials').with(
                'user'     => 'admin',
                'password' => 'passw0rd'
              ) }

              it { is_expected.to contain_profiles__jenkins__plugin('mailer').that_comes_before('Profiles::Jenkins::Plugin[configuration-as-code]') }
              it { is_expected.to contain_profiles__jenkins__plugin('git').that_comes_before('Profiles::Jenkins::Plugin[pipeline-groovy-lib]') }
              it { is_expected.to contain_profiles__jenkins__plugin('git').that_comes_before('Profiles::Jenkins::Plugin[job-dsl]') }
              it { is_expected.to contain_profiles__jenkins__plugin('ssh-credentials').that_comes_before('Profiles::Jenkins::Plugin[job-dsl]') }
              it { is_expected.to contain_profiles__jenkins__plugin('ssh-credentials').that_comes_before('Profiles::Jenkins::Plugin[pipeline-groovy-lib]') }
              it { is_expected.to contain_profiles__jenkins__plugin('git').that_notifies('Class[profiles::jenkins::controller::configuration::reload]') }
              it { is_expected.to contain_profiles__jenkins__plugin('openmfa').that_notifies('Class[profiles::jenkins::controller::configuration::reload]') }
              it { is_expected.to contain_profiles__jenkins__plugin('ansicolor').that_notifies('Class[profiles::jenkins::controller::configuration::reload]') }
              it { is_expected.to contain_profiles__jenkins__plugin('git-client').that_notifies('Class[profiles::jenkins::controller::configuration::reload]') }
              it { is_expected.to contain_profiles__jenkins__plugin('timestamper').that_notifies('Class[profiles::jenkins::controller::configuration::reload]') }
              it { is_expected.to contain_profiles__jenkins__plugin('github').that_notifies('Class[profiles::jenkins::controller::configuration::reload]') }
              it { is_expected.to contain_profiles__jenkins__plugin('configuration-as-code').that_notifies('Class[profiles::jenkins::controller::configuration::reload]') }
              it { is_expected.to contain_profiles__jenkins__plugin('docker-workflow').that_notifies('Class[profiles::jenkins::controller::configuration::reload]') }
              it { is_expected.to contain_profiles__jenkins__plugin('throttle-concurrents').that_notifies('Class[profiles::jenkins::controller::configuration::reload]') }
              it { is_expected.to contain_profiles__jenkins__plugin('kubernetes').that_notifies('Class[profiles::jenkins::controller::configuration::reload]') }
              it { is_expected.to contain_class('profiles::jenkins::cli::credentials').that_requires('Class[profiles::jenkins::controller::configuration::reload]') }
            end

            context "without hieradata" do
              let(:hiera_config) { 'spec/support/hiera/empty.yaml' }

              it { is_expected.to_not contain_profiles__puppet__puppetdb__cli('jenkins') }
            end
          end
        end
      end

      context 'on node bar.example.com' do
        let(:node) { 'bar.example.com' }

        context 'in the testing environment' do
          let(:environment) { 'testing' }

          context "with url => https://builds.foobar.com/, admin_password => letmein, role_based_authorization => true, max_concurrent_builds => 3, kubernetes_credentials_id => eks-kubeconfig, credentials => [{ id => eks-kubeconfig, type => file, filename => kubeconfig, content => kubeconfig content }], users with groups and admin pipelines" do
            let(:params) { {
              'url'                       => 'https://builds.foobar.com/',
              'admin_password'            => 'letmein',
              'role_based_authorization'  => true,
              'max_concurrent_builds'     => 3,
              'kubernetes_jnlp_image'     => 'foo',
              'kubernetes_credentials_id' => 'eks-kubeconfig',
              'credentials'               => [{ 'id' => 'eks-kubeconfig', 'type' => 'file', 'filename' => 'kubeconfig', 'content' => 'kubeconfig content' }],
              'users'                     => [
                                               { 'id' => 'foo', 'name' => 'Foo Bar', 'password' => 'baz', 'email' => 'foo@example.com', 'groups' => ['admin', 'app'] },
                                               { 'id' => 'bar', 'name' => 'Bar Baz', 'password' => 'qux', 'email' => 'bar@example.com', 'groups' => ['app'] },
                                               { 'id' => 'baz', 'name' => 'Baz Qux', 'password' => 'secret', 'email' => 'baz@example.com' }
                                             ],
              'pipelines'                 => [
                                               { 'name' => 'App Build', 'git_url' => 'git@example.com:org/app.git', 'git_ref' => 'main', 'credential_id' => 'gitkey', 'keep_builds' => 10 },
                                               { 'name' => 'Team Build', 'git_url' => 'git@example.com:org/team.git', 'git_ref' => 'main', 'credential_id' => 'gitkey', 'keep_builds' => 10, 'authorization_groups' => ['app'] },
                                               { 'name' => 'Admin Only', 'git_url' => 'git@example.com:org/admin.git', 'git_ref' => 'main', 'credential_id' => 'gitkey', 'keep_builds' => 10, 'authorization_groups' => ['admin'] }
                                             ]
            } }

            it { is_expected.to compile.with_all_deps }

            it { is_expected.to contain_profiles__jenkins__plugin('job-dsl').with(
              'ensure'        => 'present',
              'restart'       => false,
              'configuration' => {
                                   'admin_password'    => 'letmein',
                                   'concurrent_builds' => true,
                                   'pipelines'         => [
                                                            { 'name' => 'App Build', 'git_url' => 'git@example.com:org/app.git', 'git_ref' => 'main', 'credential_id' => 'gitkey', 'keep_builds' => 10 },
                                                            { 'name' => 'Team Build', 'git_url' => 'git@example.com:org/team.git', 'git_ref' => 'main', 'credential_id' => 'gitkey', 'keep_builds' => 10, 'authorization_groups' => ['app'] },
                                                            { 'name' => 'Admin Only', 'git_url' => 'git@example.com:org/admin.git', 'git_ref' => 'main', 'credential_id' => 'gitkey', 'keep_builds' => 10, 'authorization_groups' => ['admin'] }
                                                          ]
                                 }
            ) }

            it { is_expected.to contain_profiles__jenkins__plugin('throttle-concurrents').with(
              'ensure'        => 'present',
              'restart'       => false,
              'configuration' => { 'max_concurrent_builds' => 3 }
            ) }

            it { is_expected.to contain_profiles__jenkins__plugin('role-strategy').with(
              'ensure'  => 'present',
              'restart' => false
            ) }

            it { is_expected.to contain_profiles__jenkins__plugin('role-strategy').that_comes_before('Profiles::Jenkins::Plugin[configuration-as-code]') }
            it { is_expected.to contain_profiles__jenkins__plugin('role-strategy').that_notifies('Class[profiles::jenkins::controller::configuration::reload]') }

            it { is_expected.to contain_profiles__jenkins__plugin('kubernetes').with(
              'ensure'        => 'present',
              'restart'       => false,
              'configuration' => { 'jnlp_image' => 'foo' }
            ) }

            it { is_expected.to contain_file('/var/lib/jenkins/.kube').with(
              'ensure' => 'directory',
              'owner'  => 'jenkins',
              'group'  => 'jenkins',
              'mode'   => '0700'
            ) }

            it { is_expected.to contain_file('/var/lib/jenkins/.kube/config').with(
              'ensure'    => 'file',
              'owner'     => 'jenkins',
              'group'     => 'jenkins',
              'mode'      => '0600',
              'show_diff' => false
            ) }

            context 'without a kubernetes credential' do
              let(:params) { super().merge(
                { 'credentials' => [] }
              ) }

              it { expect { catalogue }.to raise_error(Puppet::ParseError, /requires one matching file credential/) }
            end

            it { is_expected.to contain_profiles__jenkins__plugin('configuration-as-code').with(
              'configuration' => {
                                   'url'                      => 'https://builds.foobar.com/',
                                   'admin_password'           => 'letmein',
                                   'views'                    => [],
                                   'pipelines'                => [
                                                                   { 'name' => 'App Build', 'git_url' => 'git@example.com:org/app.git', 'git_ref' => 'main', 'credential_id' => 'gitkey', 'keep_builds' => 10 },
                                                                   { 'name' => 'Team Build', 'git_url' => 'git@example.com:org/team.git', 'git_ref' => 'main', 'credential_id' => 'gitkey', 'keep_builds' => 10, 'authorization_groups' => ['app'] },
                                                                   { 'name' => 'Admin Only', 'git_url' => 'git@example.com:org/admin.git', 'git_ref' => 'main', 'credential_id' => 'gitkey', 'keep_builds' => 10, 'authorization_groups' => ['admin'] }
                                                                 ],
                                   'users'                    => [
                                                                   { 'id' => 'foo', 'name' => 'Foo Bar', 'password' => 'baz', 'email' => 'foo@example.com', 'groups' => ['admin', 'app'] },
                                                                   { 'id' => 'bar', 'name' => 'Bar Baz', 'password' => 'qux', 'email' => 'bar@example.com', 'groups' => ['app'] },
                                                                   { 'id' => 'baz', 'name' => 'Baz Qux', 'password' => 'secret', 'email' => 'baz@example.com' }
                                                                 ],
                                   'role_based_authorization' => true
                                 }
            ) }

            context 'with configuration-as-code YAML loaded' do
              let(:content) { YAML.load(catalogue.resource('file', 'configuration-as-code configuration').send(:parameters)[:content]) }

              it { expect(content['jenkins']['projectNamingStrategy']).to eq({ 'roleBased' => { 'forceExistingJobs' => true } }) }
              it { expect(content['jenkins']['authorizationStrategy']).to eq(
                {
                  'roleBased' => {
                    'roles' => {
                      'global' => [
                        {'name' => 'admin', 'permissions' => ['Overall/Administer'], 'entries' => [{ 'user' => 'admin'}, {'user' => 'foo' }] },
                        {'name' => 'authenticated', 'permissions' => ['Overall/Read'], 'entries' => [{ 'group' => 'authenticated' }] }
                      ],
                      'items' => [
                        {
                          'name' => 'users',
                          'pattern' => '^(?!(admin-only)$)[\w-]*',
                          'permissions' => ['Job/Build', 'Job/Cancel', 'Job/Discover', 'Job/Read', 'Job/Workspace', 'Run/Replay'],
                          'entries' => [{ 'user' => 'baz' }]
                        },
                        {
                          'name' => 'app',
                          'pattern' => '^(team-build)$',
                          'permissions' => ['Job/Build', 'Job/Cancel', 'Job/Discover', 'Job/Read', 'Job/Workspace', 'Run/Replay'],
                          'entries' => [{ 'user' => 'bar' }]
                        }
                      ]
                    }
                  }
                }
              ) }
            end
          end

          context "with url => https://builds.foobar.com/, admin_password => letmein, mfa => true, timestamps => true, output_colormap => gnome-terminal, docker_registry_url => https://docker.registry.com/, private_key => 'dcba4321', credentials => [{ id => 'foo', type => 'string', secret => 'bla'}, { id => 'awscred', type => 'aws', access_key => 'aws_key', secret_key => 'aws_secret'}, { id => 'userpass', type => 'username_password', username => 'foo', password => 'bar'}], global_libraries => { git_url => 'git@example.com:org/repo.git', git_ref => 'main', credential_id => 'mygitcred'}, pipelines => { 'name' => 'myrepo', 'git_url' => 'git@example.com:org/myrepo.git', 'git_ref' => 'refs/heads/main', 'credential_id' => 'mygitcred', 'keep_builds' => 5}, users => {'id' => 'foo', 'name' => 'Foo Bar', 'password' => 'baz', 'email' => 'foo@example.com'} and puppetdb_url => 'https://foobar.com:4567'" do
            let(:params) { {
              'url'                 => 'https://builds.foobar.com/',
              'admin_password'      => 'letmein',
              'mfa'                 => true,
              'timestamps'          => true,
              'output_colormap'     => 'gnome-terminal',
              'docker_registry_url' => 'https://docker.registry.com/',
              'private_key'         => 'dcba4321',
              'credentials'         => [
                                         { 'id' => 'foo', 'type' => 'string', 'secret' => 'bla' },
                                         { 'id' => 'awscred', 'type' => 'aws', 'access_key' => 'aws_key', 'secret_key' => 'aws_secret' },
                                         { 'id' => 'filecred', 'type' => 'file', 'filename' => 'my_file.txt', 'content' => 'filecontent' },
                                         { 'id' => 'userpass', 'type' => 'username_password', 'username' => 'foo', 'password' => 'bar' },
                                         { 'id' => 'ghapp', 'type' => 'github_app', 'app_id' => '1234567', 'private_key' => 'ghappkey', 'owner' => 'cultuurnet' }
                                       ],
              'github_hook_url'     => 'https://builds.foobar.com/github-webhook/',
              'github_servers'      => {
                                         'credentials_id'   => 'github-token',
                                         'name'             => 'GitHub',
                                         'api_url'          => 'https://api.github.com',
                                         'manage_hooks'     => true
                                       },
              'global_libraries'    => { 'git_url' => 'git@example.com:org/repo.git', 'git_ref' => 'main', 'credential_id' => 'mygitcred' },
              'pipelines'           => { 'name' => 'myrepo', 'git_url' => 'git@example.com:org/myrepo.git', 'git_ref' => 'refs/heads/main', 'credential_id' => 'mygitcred', 'keep_builds' => 5 },
              'views'               => [{ 'name' => 'foo', 'regex' => 'foo.*' }, { 'name' => 'bar', 'regex' => 'bar.*' }],
              'users'               => { 'id' => 'foo', 'name' => 'Foo Bar', 'password' => 'baz', 'email' => 'foo@example.com' },
              'puppetdb_url'        => 'http://foobar.com:4567'
            } }

            it { is_expected.to contain_profiles__jenkins__plugin('configuration-as-code').with(
              'configuration' => {
                                   'url'            => 'https://builds.foobar.com/',
                                   'admin_password' => 'letmein',
                                   'views'          => [{ 'name' => 'foo', 'regex' => 'foo.*' }, { 'name' => 'bar', 'regex' => 'bar.*' }]
                                 }
            ) }

            it { is_expected.to contain_profiles__jenkins__plugin('openmfa').with(
              'ensure'        => 'present',
              'restart'       => false,
              'configuration' => {
                                   'issuer' => 'Jenkins publiq (testing)'
                                 }
            ) }

            it { is_expected.to contain_profiles__jenkins__plugin('ansicolor').with(
              'ensure'        => 'present',
              'restart'       => false,
              'configuration' => { 'colormap_name' => 'gnome-terminal' }
            ) }

            it { is_expected.to contain_profiles__jenkins__plugin('timestamper').with(
              'ensure'        => 'present',
              'restart'       => false,
              'configuration' => {
                                   'elapsed_time_format' => "'<b>'HH:mm:ss.SSS'</b> '",
                                   'system_time_format'  => "'<b>'yyyy-MM-dd'T'HH:mm:ss.SSSZ'</b> '"
                                 }
            ) }

            context 'with timestamper YAML loaded' do
              let(:content) { YAML.load(catalogue.resource('file', 'timestamper configuration').send(:parameters)[:content]) }

              it { expect(content['unclassified']['timestamper']).to eq({ 'allPipelines' => true, 'elapsedTimeFormat' => "'<b>'HH:mm:ss.SSS'</b> '", 'systemTimeFormat' => "'<b>'yyyy-MM-dd'T'HH:mm:ss.SSSZ'</b> '" }) }
            end

            it { is_expected.to contain_profiles__jenkins__plugin('plain-credentials').with(
              'ensure'        => 'present',
              'restart'       => false,
              'configuration' => [
                                   { 'id' => 'foo', 'type' => 'string', 'secret' => 'bla' },
                                   { 'id' => 'filecred', 'type' => 'file', 'filename' => 'my_file.txt', 'content' => 'filecontent' },
                                   { 'id' => 'userpass', 'type' => 'username_password', 'username' => 'foo', 'password' => 'bar' }
                                 ]
            ) }

            it { is_expected.to contain_profiles__jenkins__plugin('github').with(
              'ensure'        => 'present',
              'restart'       => false,
              'configuration' => {
                                   'hook_url' => 'https://builds.foobar.com/github-webhook/',
                                   'servers'  => [{
                                                    'credentials_id'    => 'github-token',
                                                    'name'              => 'GitHub',
                                                    'api_url'           => 'https://api.github.com',
                                                    'manage_hooks'      => true
                                                  }]
                                 }
            ) }

            it { is_expected.to contain_profiles__jenkins__plugin('aws-credentials').with(
              'ensure'        => 'present',
              'restart'       => false,
              'configuration' => [{ 'id' => 'awscred', 'type' => 'aws', 'access_key' => 'aws_key', 'secret_key' => 'aws_secret' }]
            ) }

            it { is_expected.to contain_profiles__jenkins__plugin('github-branch-source').with(
              'ensure'        => 'present',
              'restart'       => false,
              'configuration' => [{ 'id' => 'ghapp', 'type' => 'github_app', 'app_id' => '1234567', 'private_key' => 'ghappkey', 'owner' => 'cultuurnet' }]
            ) }

            it { is_expected.to contain_profiles__jenkins__plugin('github-branch-source').that_notifies('Class[profiles::jenkins::controller::configuration::reload]') }

            it { is_expected.to contain_profiles__jenkins__plugin('ssh-credentials').with(
              'ensure'        => 'present',
              'restart'       => false,
              'configuration' => [
                                   { 'id' => 'jenkins@jenkins.publiq.be', 'type' => 'private_key', 'key' => 'dcba4321' }
                                 ]
            ) }

            it { is_expected.to contain_profiles__jenkins__plugin('pipeline-groovy-lib').with(
              'ensure'        => 'present',
              'restart'       => false,
              'configuration' => [{ 'git_url' => 'git@example.com:org/repo.git', 'git_ref' => 'main', 'credential_id' => 'mygitcred' }]
            ) }

            it { is_expected.to contain_profiles__jenkins__plugin('job-dsl').with(
              'ensure'        => 'present',
              'restart'       => false,
              'configuration' => {
                                   'admin_password'    => 'letmein',
                                   'concurrent_builds' => false,
                                   'pipelines'         => {
                                                            'name' => 'myrepo',
                                                            'git_url' => 'git@example.com:org/myrepo.git',
                                                            'git_ref' => 'refs/heads/main',
                                                            'credential_id' => 'mygitcred',
                                                            'keep_builds' => 5
                                                          }
                                 }
            ) }

            it { is_expected.to contain_profiles__jenkins__plugin('docker-workflow').with(
              'ensure'        => 'present',
              'restart'       => false,
              'configuration' => {
                                   'docker_label'        => 'docker',
                                   'docker_registry_url' => 'https://docker.registry.com/'
                                 }
            ) }

            it { is_expected.to contain_file('jenkins users').with(
              'ensure' => 'file',
              'path'   => '/var/lib/jenkins/casc_config/users.yaml'
            ) }

            it { is_expected.to contain_file('jenkins users').with_content(/^[-\s]*id: 'foo'$/) }
            it { is_expected.to contain_file('jenkins users').with_content(/^[-\s]*name: 'Foo Bar'$/) }
            it { is_expected.to contain_file('jenkins users').with_content(/^[-\s]*password: 'baz'$/) }
            it { is_expected.to contain_file('jenkins users').with_content(/^[-\s]*emailAddress: 'foo@example.com'$/) }

            it { is_expected.to contain_class('profiles::jenkins::controller::configuration::private_key').with(
              'key' => 'dcba4321'
            ) }

            it { is_expected.to contain_profiles__puppet__puppetdb__cli('jenkins').with(
              'certificate_name' => 'jenkins-controller-testing-30ufKqvj',
              'server_urls'      => 'http://foobar.com:4567'
            ) }

            it { is_expected.to contain_class('profiles::jenkins::cli::credentials').with(
              'user'     => 'admin',
              'password' => 'letmein'
            ) }

            it { is_expected.to contain_profiles__jenkins__plugin('plain-credentials').that_notifies('Class[profiles::jenkins::controller::configuration::reload]') }
            it { is_expected.to contain_profiles__jenkins__plugin('ssh-credentials').that_notifies('Class[profiles::jenkins::controller::configuration::reload]') }
            it { is_expected.to contain_profiles__jenkins__plugin('aws-credentials').that_notifies('Class[profiles::jenkins::controller::configuration::reload]') }
            it { is_expected.to contain_file('jenkins users').that_requires('Profiles::Jenkins::Plugin[mailer]') }
            it { is_expected.to contain_file('jenkins users').that_notifies('Class[profiles::jenkins::controller::configuration::reload]') }
          end

          context "with url => https://builds.foobar.com/, admin_password => letmein, docker_registry_url => https://docker2.registry.com/, private_key => abcd1234, credentials => [{ id => 'token1', type => 'string', secret => 'secret1'}, { id => 'token2', type => 'string', secret => 'secret2'}, { id => 'key1', type => 'private_key', key => 'privkey1'}, { id => 'key2', type => 'private_key', key => 'privkey2'}, { id => 'awscred1', type => 'aws', access_key => 'aws_key1', secret_key => 'aws_secret1'}, { id => 'awscred2', type => 'aws', access_key => 'aws_key2', secret_key => 'aws_secret2'}, { 'id' => 'myfile1', 'type' => 'file', 'filename' => 'my_file1.txt', 'content' => 'spec testfile content 1'}, { 'id' => 'myfile2', 'type' => 'file', 'filename' => 'my_file2.txt', 'content' => 'spec testfile content 2'}], global_libraries => [{'git_url' => 'git@foo.com:bar/baz.git', 'git_ref' => 'develop', 'credential_id' => 'gitkey'}, {'git_url' => 'git@example.com:org/repo.git', 'git_ref' => 'main', 'credential_id' => 'mygitcred'}, { id => 'userpass1', type => 'username_password', username => 'foo1', password => 'bar1'}, { id => 'userpass2', type => 'username_password', username => 'foo2', password => 'bar2'}], pipelines => [{ 'name' => 'baz', 'git_url' => 'git@github.com:bar/baz.git', 'git_ref' => 'refs/heads/develop', 'credential_id' => 'gitkey', keep_builds => 10 }, { 'name' => 'repo', 'git_url' => 'git@example.com:org/repo.git', 'git_ref' => 'main', 'credential_id' => 'mygitcred', keep_builds => '2'}], views => [{ 'name' => 'myview', regex => 'myregex.*' }] and users => [{'id' => 'user1', 'name' => 'User One', 'password' => 'passw0rd1', 'email' => 'user1@example.com'}, {'id' => 'user2', 'name' => 'User Two', 'password' => 'passw0rd2', 'email' => 'user2@example.com'}]" do
            let(:params) { {
              'url'                 => 'https://builds.foobar.com/',
              'admin_password'      => 'letmein',
              'docker_registry_url' => 'https://docker2.registry.com/',
              'private_key'         => 'abcd1234',
              'credentials'         => [
                                         { 'id' => 'token1', 'type' => 'string', 'secret' => 'secret1' },
                                         { 'id' => 'token2', 'type' => 'string', 'secret' => 'secret2' },
                                         { 'id' => 'key1', 'type' => 'private_key', 'key' => 'privkey1' },
                                         { 'id' => 'key2', 'type' => 'private_key', 'key' => 'privkey2' },
                                         { 'id' => 'awscred1', 'type' => 'aws', 'access_key' => 'aws_key1', 'secret_key' => 'aws_secret1' },
                                         { 'id' => 'awscred2', 'type' => 'aws', 'access_key' => 'aws_key2', 'secret_key' => 'aws_secret2' },
                                         { 'id' => 'myfile1', 'type' => 'file', 'filename' => 'my_file1.txt', 'content' => 'spec testfile content 1' },
                                         { 'id' => 'myfile2', 'type' => 'file', 'filename' => 'my_file2.txt', 'content' => 'spec testfile content 2' },
                                         { 'id' => 'userpass1', 'type' => 'username_password', 'username' => 'foo1', 'password' => 'bar1' },
                                         { 'id' => 'userpass2', 'type' => 'username_password', 'username' => 'foo2', 'password' => 'bar2' },
                                       ],
              'global_libraries'    => [
                                         {
                                           'git_url'       => 'git@foo.com:bar/baz.git',
                                           'git_ref'       => 'develop',
                                           'credential_id' => 'gitkey'
                                         },
                                         {
                                           'git_url'       => 'git@example.com:org/repo.git',
                                           'git_ref'       => 'main',
                                           'credential_id' => 'mygitcred'
                                         }
                                       ],
              'pipelines'           => [
                                         {
                                           'name'          => 'baz',
                                           'git_url'       => 'git@github.com:bar/baz.git',
                                           'git_ref'       => 'refs/heads/develop',
                                           'credential_id' => 'gitkey',
                                           'keep_builds'   => 10
                                         },
                                         {
                                           'name'          => 'repo',
                                           'git_url'       => 'git@example.com:org/repo.git',
                                           'git_ref'       => 'main',
                                           'credential_id' => 'mygitcred',
                                           'keep_builds'   => 2
                                         }
                                       ],
              'views'               => [{ 'name' => 'myview', 'regex' => 'myregex.*' }],
              'users'               => [
                                         { 'id' => 'user1', 'name' => 'User One', 'password' => 'passw0rd1', 'email' => 'user1@example.com' },
                                         { 'id' => 'user2', 'name' => 'User Two', 'password' => 'passw0rd2', 'email' => 'user2@example.com' }
                                       ]
            } }

            it { is_expected.to contain_profiles__jenkins__plugin('configuration-as-code').with(
              'configuration' => {
                                   'url'            => 'https://builds.foobar.com/',
                                   'admin_password' => 'letmein',
                                   'views'          => [{ 'name' => 'myview', 'regex' => 'myregex.*' }]
                                 }
            ) }

            it { is_expected.to contain_profiles__jenkins__plugin('plain-credentials').with(
              'ensure'        => 'present',
              'restart'       => false,
              'configuration' => [
                                   { 'id' => 'token1', 'type' => 'string', 'secret' => 'secret1' },
                                   { 'id' => 'token2', 'type' => 'string', 'secret' => 'secret2' },
                                   { 'id' => 'myfile1', 'type' => 'file', 'filename' => 'my_file1.txt', 'content' => 'spec testfile content 1' },
                                   { 'id' => 'myfile2', 'type' => 'file', 'filename' => 'my_file2.txt', 'content' => 'spec testfile content 2' },
                                   { 'id' => 'userpass1', 'type' => 'username_password', 'username' => 'foo1', 'password' => 'bar1' },
                                   { 'id' => 'userpass2', 'type' => 'username_password', 'username' => 'foo2', 'password' => 'bar2' }
                                 ]
            ) }

            it { is_expected.to contain_profiles__jenkins__plugin('ssh-credentials').with(
              'ensure'        => 'present',
              'restart'       => false,
              'configuration' => [
                                   { 'id' => 'key1', 'type' => 'private_key', 'key' => 'privkey1' },
                                   { 'id' => 'key2', 'type' => 'private_key', 'key' => 'privkey2' },
                                   { 'id' => 'jenkins@jenkins.publiq.be', 'type' => 'private_key', 'key' => 'abcd1234' }
                                 ]
            ) }

            it { is_expected.to contain_profiles__jenkins__plugin('aws-credentials').with(
              'ensure'        => 'present',
              'restart'       => false,
              'configuration' => [
                                   { 'id' => 'awscred1', 'type' => 'aws', 'access_key' => 'aws_key1', 'secret_key' => 'aws_secret1' },
                                   { 'id' => 'awscred2', 'type' => 'aws', 'access_key' => 'aws_key2', 'secret_key' => 'aws_secret2' }
                                 ]
            ) }

            it { is_expected.to contain_profiles__jenkins__plugin('pipeline-groovy-lib').with(
              'ensure'        => 'present',
              'restart'       => false,
              'configuration' => [
                                   {
                                     'git_url'       => 'git@foo.com:bar/baz.git',
                                     'git_ref'       => 'develop',
                                     'credential_id' => 'gitkey'
                                   },
                                   {
                                     'git_url'       => 'git@example.com:org/repo.git',
                                     'git_ref'       => 'main',
                                     'credential_id' => 'mygitcred'
                                   }
                                 ]
            ) }

            it { is_expected.to contain_profiles__jenkins__plugin('job-dsl').with(
              'ensure'        => 'present',
              'restart'       => false,
              'configuration' => {
                                   'admin_password'    => 'letmein',
                                   'concurrent_builds' => false,
                                   'pipelines'         => [{
                                                            'name'          => 'baz',
                                                            'git_url'       => 'git@github.com:bar/baz.git',
                                                            'git_ref'       => 'refs/heads/develop',
                                                            'credential_id' => 'gitkey',
                                                            'keep_builds'   => 10
                                                          }, {
                                                            'name'          => 'repo',
                                                            'git_url'       => 'git@example.com:org/repo.git',
                                                            'git_ref'       => 'main',
                                                            'credential_id' => 'mygitcred',
                                                            'keep_builds'   => 2
                                                          }]
                                  }
            ) }

            it { is_expected.to contain_profiles__jenkins__plugin('docker-workflow').with(
              'ensure'        => 'present',
              'restart'       => false,
              'configuration' => {
                                   'docker_label'        => 'docker',
                                   'docker_registry_url' => 'https://docker2.registry.com/'
                                 }
            ) }

            it { is_expected.to contain_file('jenkins users').with_content(/^[-\s]*id: 'user1'$/) }
            it { is_expected.to contain_file('jenkins users').with_content(/^[-\s]*name: 'User One'$/) }
            it { is_expected.to contain_file('jenkins users').with_content(/^[-\s]*password: 'passw0rd1'$/) }
            it { is_expected.to contain_file('jenkins users').with_content(/^[-\s]*emailAddress: 'user1@example.com'$/) }

            it { is_expected.to contain_file('jenkins users').with_content(/^[-\s]*id: 'user2'$/) }
            it { is_expected.to contain_file('jenkins users').with_content(/^[-\s]*name: 'User Two'$/) }
            it { is_expected.to contain_file('jenkins users').with_content(/^[-\s]*password: 'passw0rd2'$/) }
            it { is_expected.to contain_file('jenkins users').with_content(/^[-\s]*emailAddress: 'user2@example.com'$/) }

            it { is_expected.to contain_class('profiles::jenkins::controller::configuration::private_key').with(
              'key' => 'abcd1234'
            ) }

            it { is_expected.to contain_class('profiles::jenkins::cli::credentials').with(
              'user'     => 'admin',
              'password' => 'letmein'
            ) }

            it { is_expected.to contain_profiles__jenkins__plugin('plain-credentials').that_notifies('Class[profiles::jenkins::controller::configuration::reload]') }
            it { is_expected.to contain_profiles__jenkins__plugin('ssh-credentials').that_notifies('Class[profiles::jenkins::controller::configuration::reload]') }
          end
        end
      end

      context "without parameters" do
        let(:params) { {} }

        it { expect { catalogue }.to raise_error(Puppet::ParseError, /expects a value for parameter 'url'/) }
        it { expect { catalogue }.to raise_error(Puppet::ParseError, /expects a value for parameter 'admin_password'/) }
      end
    end
  end
end
