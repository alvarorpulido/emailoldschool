Vagrant.configure("2") do |config|

  config.vm.box = "debian/bookworm64"

  # ---------- DNS ----------
  config.vm.define "dns" do |dns|
    dns.vm.hostname = "dns.example.test"
    dns.vm.network "private_network", ip: "192.168.57.10"
    dns.vm.provision "shell", path: "provision/dns.sh"
  end

  # ---------- SERVIDOR CORREO ----------
  config.vm.define "srv" do |srv|
    srv.vm.hostname = "srv.example.test"
    srv.vm.network "private_network", ip: "192.168.57.20"
    srv.vm.provision "shell", path: "provision/srv.sh"
  end

end