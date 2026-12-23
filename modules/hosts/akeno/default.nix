{
  self,
  ...
}:
let
  hostname = baseNameOf ./.;
in
{
  flake.nixosConfigurations.${hostname} = self.lib.mkHost hostname [
    "adguardhome"
    "preservation"
    "profileServer"
    "tailscale"
    "unbound"
  ];

  flake.nixosModules."${hostname}Configuration" =
    { pkgs, ... }:
    {
      networking = {
        hostName = "${hostname}";
        hostId = "8bf451d1";
      };

      topology.self = {
        name = "${hostname}";
        hardware.info = "Server at other house";
      };

      preservation = {
        enable = true;
        preserveAt."/persist" = {
          directories = [
            "/etc/NetworkManager/system-connections"
            "/var/lib/NetworkManager"
            "/var/lib/tailscale"
            "/var/lib/bluetooth"
            "/var/lib/fwupd"
            "/var/lib/private/AdGuardHome"
            "/var/lib/unbound"
            "/var/log"
          ];
          files = [
            "/etc/ssh/ssh_host_ed25519_key"
            "/etc/ssh/ssh_host_ed25519_key.pub"
            {
              file = "/etc/machine-id";
              inInitrd = true;
            }
          ];
        };
      };

      hardware = {
        enableRedistributableFirmware = true;
        cpu.intel.updateMicrocode = true;
        enableAllFirmware = true;
        graphics = {
          enable = true;
          enable32Bit = true;
          extraPackages = with pkgs; [
            intel-media-driver
            vpl-gpu-rt
            intel-compute-runtime-legacy1
          ];
        };
      };
    };
}
