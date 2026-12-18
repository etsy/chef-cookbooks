require './spec/spec_helper'

recipe 'fb_apache::default', :unsupported => [:mac_os_x] do |tc|
  { nil => :reload, true => :restart }.each do |opt_in, action|
    context "with restart_on_config_change set to #{opt_in.inspect}" do
      let(:chef_run) do
        tc.chef_run do |node|
          allow_any_instance_of(Chef::Node).to receive(:in_shard?).and_return(true)
          node.automatic['platform_family'] = 'rhel'
          node.override['fb_apache']['restart_on_config_change'] = opt_in unless opt_in.nil?
        end
      end

      %w{
        /etc/httpd/conf/httpd.conf
        /etc/httpd/conf.d/fb_sites.conf
        /etc/httpd/conf.d/fb_apache.conf
      }.each do |path|
        it "schedules a delayed #{action} for #{path}" do
          expect(chef_run.template(path)).to notify('service[apache]').
            to(action).delayed
        end
      end
    end
  end
end
