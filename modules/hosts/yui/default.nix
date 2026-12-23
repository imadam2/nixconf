{
  self,
  ...
}:
let
  hostname = baseNameOf ./.;
in
{
  flake.nixosConfigurations.${hostname} = self.lib.mkHost hostname [
    "nfs"
    "preservation"
    "profileServer"
    "virtualization"
  ];

  flake.nixosModules."${hostname}Configuration" =
    { lib, ... }:
    {
      networking = {
        hostName = "${hostname}";
        hostId = "64b5b346";
      };

      services.openssh.permitRootLogin = "yes";

      networking.networkmanager.ensureProfiles.profiles.lan.connection.interface-name =
        lib.mkForce "eno1";
      networking.networkmanager.ensureProfiles.profiles.vlan20.vlan.parent = lib.mkForce "eno1";

      preservation = {
        enable = true;
        preserveAt."/persist" = {
          directories = [
            "/var/lib/libvirt"
            "/var/lib/swtpm-localca"
            "/var/lib/nfs"
          ];
        };
      };

      networking.firewall = {
        allowedTCPPorts = [
          2049
        ];
      };

      fileSystems."/export/share" = {
        device = "/mnt/nvme0/isos";
        fsType = "none";
        options = [
          "bind"
          "nofail"
        ];
      };

      services = {
        nfs = {
          server = {
            enable = true;
            exports = ''
              /export/share 10.1.0.0/16(rw,sync,nohide,insecure,fsid=0,no_subtree_check)
            '';
          };
        };
      };
    };
}
