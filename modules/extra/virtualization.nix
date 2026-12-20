{ ... }:
{
  flake.nixosModules.virtualization =
    { config, pkgs, ... }:
    {
      services.spice-vdagentd.enable = true;

      virtualisation = {
        spiceUSBRedirection.enable = true;
        libvirtd = {
          enable = true;
          qemu = {
            swtpm.enable = true;
          };
        };
      };

      users.users.${config.my.username} = {
        extraGroups = [
          "libvirtd"
          "kvm"
        ];
      };

      networking.networkmanager.ensureProfiles.profiles = {
        lan = {
          connection = {
            id = "lan";
            type = "ethernet";
            interface-name = "enp4s0";
            autoconnect = "true";
            autoconnect-priority = "10";
          };
          ipv4 = {
            method = "auto";
            route1 = "10.1.20.0/24,10.1.10.1";
          };
          ipv6.method = "auto";
        };
        br-vms = {
          connection = {
            id = "br-vms";
            type = "bridge";
            interface-name = "br-vms";
            autoconnect = "true";
          };
          bridge.stp = "false";
          ipv4.method = "disabled";
          ipv6.method = "disabled";
        };

        vlan20 = {
          connection = {
            id = "vlan20";
            type = "vlan";
            interface-name = "vlan20";
            master = "br-vms";
            slave-type = "bridge";
            autoconnect = "true";
          };
          vlan = {
            id = "20";
            parent = "enp4s0";
          };
        };
      };

      environment.systemPackages = with pkgs; [
        _86box-with-roms
        qemu
        spice
        spice-gtk
        spice-protocol
        virt-manager
        virt-viewer
        virtio-win
        win-spice
      ];
    };
}
