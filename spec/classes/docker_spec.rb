describe 'profiles::docker' do
  include_examples 'operating system support'

  on_supported_os.each do |os, facts|
    context "on #{os}" do
      let(:facts) { facts }

      context "without parameters" do
        let(:params) { {} }

        it { is_expected.to compile.with_all_deps }

        it { is_expected.to contain_class('profiles::firewall') }

        it { is_expected.to contain_apt__source('docker') }

        it { is_expected.to contain_class('profiles::docker').with(
          'experimental'           => false,
          'schedule_prune'         => true,
          'lvm'                    => false,
          'volume_group'           => nil,
          'docker_volume_size'     => nil,
          'containerd_volume_size' => '10G',
          'ecr_registries'         => [],
          'ecr_users'              => [],
          'log_driver'             => 'json-file',
          'log_opt'                => ['max-size=50m', 'max-file=5']
        ) }

        it { is_expected.to contain_file('/var/lib/docker').with(
          'ensure' => 'directory',
          'mode'   => '0710'
        ) }

        it { is_expected.to contain_file('/var/lib/containerd').with(
          'ensure' => 'directory',
          'mode'   => '0700'
        ) }

        it { is_expected.to contain_class('docker').with(
          'use_upstream_package_source' => false,
          'extra_parameters'            => [ '--experimental=false'],
          'docker_users'                => [],
          'log_driver'                  => 'json-file',
          'log_opt'                     => ['max-size=50m', 'max-file=5']
        ) }

        it { is_expected.not_to contain_profiles__jenkins__node_labels('docker') }

        it { is_expected.to_not contain_profiles__lvm__mount('dockerdata') }
        it { is_expected.to_not contain_mount('/var/lib/docker') }

        it { is_expected.to_not contain_profiles__lvm__mount('containerddata') }
        it { is_expected.to_not contain_mount('/var/lib/containerd') }

        it { is_expected.to contain_class('profiles::docker::ecr_login').with(
          'registries' => [],
          'users'      => []
        ) }

        it { is_expected.to_not contain_package('qemu-user-static') }

        it { is_expected.to contain_collectd__plugin__filter__rule('ignore_docker_mounts').with(
          'chain' => 'PostCache'
        ) }

        it { is_expected.to contain_collectd__plugin__filter__match('df_plugin_docker_mounts').with(
          'chain'   => 'PostCache',
          'rule'    => 'ignore_docker_mounts',
          'plugin'  => 'regex',
          'options' => {
                         'Plugin'         => '^df$',
                         'PluginInstance' => '^(data-docker-tmp|var-lib-docker-tmp|var-lib-containerd-tmp|run-docker).*'
                       }
        ) }

        it { is_expected.to contain_collectd__plugin__filter__target('ignore_docker_mounts').with(
          'chain'   => 'PostCache',
          'rule'    => 'ignore_docker_mounts',
          'plugin'  => 'stop'
        ) }

        it { is_expected.to contain_cron('docker system prune').with(
          'ensure'      => 'present',
          'command'     => '/usr/bin/docker system prune -f -a --volumes',
          'environment' => ['MAILTO=infra+cron@publiq.be'],
          'hour'        => '3',
          'minute'      => '30',
          'weekday'     => ['0', '2', '4', '6'],
        ) }

        it { is_expected.to contain_apt__source('docker').that_comes_before('Class[docker]') }
        it { is_expected.to contain_class('profiles::firewall').that_comes_before('Class[docker]') }
        it { is_expected.to contain_file('/var/lib/docker').that_comes_before('Class[docker]') }
        it { is_expected.to contain_file('/var/lib/containerd').that_comes_before('Class[docker]') }
        it { is_expected.to contain_class('profiles::docker::ecr_login').that_requires('Class[docker]') }

        context 'with all virtual resources collected' do
          let(:pre_condition) { 'Profiles::Jenkins::Node_labels <| |>' }

          it { is_expected.to contain_profiles__jenkins__node_labels('docker').with(
            'content' => 'docker'
          ) }
        end
      end

      context "with experimental => true, lvm => true, volume_group => dockervg, docker_volume_size => 5G, containerd_volume_size => 20G, ecr_registries => my.registry.com, ecr_users => ubuntu and schedule_prune => false" do
        let(:params) { {
          'experimental'           => true,
          'schedule_prune'         => false,
          'lvm'                    => true,
          'volume_group'           => 'dockervg',
          'docker_volume_size'     => '5G',
          'containerd_volume_size' => '20G',
          'ecr_registries'         => 'my.registry.com',
          'ecr_users'              => 'ubuntu'
        } }

        context "with volume_group dockervg present" do
          let(:pre_condition) { 'volume_group { "dockervg": ensure => "present" }' }

          it { is_expected.to compile.with_all_deps }

          it { is_expected.to contain_profiles__lvm__mount('dockerdata').with(
            'volume_group' => 'dockervg',
            'size'         => '5G',
            'mountpoint'   => '/data/docker',
            'fs_type'      => 'ext4',
            'owner'        => 'root',
            'group'        => 'root'
          ) }

          it { is_expected.to contain_profiles__lvm__mount('containerddata').with(
            'volume_group' => 'dockervg',
            'size'         => '20G',
            'mountpoint'   => '/data/containerd',
            'fs_type'      => 'ext4',
            'owner'        => 'root',
            'group'        => 'root'
          ) }

          it { is_expected.to contain_mount('/var/lib/docker').with(
            'ensure'  => 'mounted',
            'device'  => '/data/docker',
            'fstype'  => 'none',
            'options' => 'rw,bind'
          ) }

          it { is_expected.to contain_mount('/var/lib/containerd').with(
            'ensure'  => 'mounted',
            'device'  => '/data/containerd',
            'fstype'  => 'none',
            'options' => 'rw,bind'
          ) }

          it { is_expected.to contain_file('/var/lib/docker').with(
            'ensure' => 'directory',
            'mode'   => '0710'
          ) }

          it { is_expected.to contain_file('/var/lib/containerd').with(
            'ensure' => 'directory',
            'mode'   => '0700'
          ) }

          it { is_expected.to contain_class('docker').with(
            'use_upstream_package_source' => false,
            'extra_parameters'            => [ '--experimental=true'],
            'docker_users'                => []
          ) }

          it { is_expected.to contain_package('qemu-user-static') }

          it { is_expected.to contain_class('profiles::docker::ecr_login').with(
            'registries' => 'my.registry.com',
            'users'      => 'ubuntu'
          ) }

          it { is_expected.to contain_cron('docker system prune').with(
            'ensure' => 'absent'
          ) }

          it { is_expected.to contain_mount('/var/lib/docker').that_requires('Profiles::Lvm::Mount[dockerdata]') }
          it { is_expected.to contain_mount('/var/lib/docker').that_requires('File[/var/lib/docker]') }
          it { is_expected.to contain_mount('/var/lib/docker').that_comes_before('Class[docker]') }
          it { is_expected.to contain_mount('/var/lib/containerd').that_requires('Profiles::Lvm::Mount[containerddata]') }
          it { is_expected.to contain_mount('/var/lib/containerd').that_requires('File[/var/lib/containerd]') }
          it { is_expected.to contain_mount('/var/lib/containerd').that_comes_before('Class[docker]') }
          it { is_expected.to contain_cron('docker system prune').that_requires('Class[docker]') }
        end
      end

      context "with lvm => true, volume_group => myvg, docker_volume_size => 10G, ecr_registries => [ registry1.com, registry2.com] and ecr_users => [jenkins, root]" do
        let(:params) { {
          'lvm'                    => true,
          'volume_group'           => 'myvg',
          'docker_volume_size'     => '10G',
          'ecr_registries'         => ['registry1.com', 'registry2.com'],
          'ecr_users'              => ['jenkins', 'root']
        } }

        context "with volume_group myvg present" do
          let(:pre_condition) { 'volume_group { "myvg": ensure => "present" }' }

          it { is_expected.to compile.with_all_deps }

          it { is_expected.to contain_profiles__lvm__mount('dockerdata').with(
            'volume_group' => 'myvg',
            'size'         => '10G',
            'mountpoint'   => '/data/docker',
            'fs_type'      => 'ext4',
            'owner'        => 'root',
            'group'        => 'root'
          ) }

          it { is_expected.to contain_mount('/var/lib/docker').with(
            'ensure'  => 'mounted',
            'device'  => '/data/docker',
            'fstype'  => 'none',
            'options' => 'rw,bind'
          ) }

          it { is_expected.to contain_profiles__lvm__mount('containerddata').with(
            'volume_group' => 'myvg',
            'size'         => '10G',
            'mountpoint'   => '/data/containerd',
            'fs_type'      => 'ext4',
            'owner'        => 'root',
            'group'        => 'root'
          ) }

          it { is_expected.to contain_mount('/var/lib/containerd').with(
            'ensure'  => 'mounted',
            'device'  => '/data/containerd',
            'fstype'  => 'none',
            'options' => 'rw,bind'
          ) }

          it { is_expected.to contain_file('/var/lib/docker').with(
            'ensure' => 'directory',
            'mode'   => '0710'
          ) }

          it { is_expected.to contain_file('/var/lib/containerd').with(
            'ensure' => 'directory',
            'mode'   => '0700'
          ) }

          it { is_expected.to contain_class('profiles::docker::ecr_login').with(
            'registries' => ['registry1.com', 'registry2.com'],
            'users'      => ['jenkins', 'root']
          ) }
        end
      end

      context "with log_driver => local and log_opt => [max-size=50m, max-file=3]" do
        let(:params) { {
          'log_driver' => 'local',
          'log_opt'    => ['max-size=50m', 'max-file=3']
        } }

        it { is_expected.to compile.with_all_deps }

        it { is_expected.to contain_class('docker').with(
          'log_driver' => 'local',
          'log_opt'    => ['max-size=50m', 'max-file=3']
        ) }
      end
    end
  end
end
