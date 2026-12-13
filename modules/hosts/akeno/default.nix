{
  self,
  inputs,
  ...
}:
let
  hostname = baseNameOf ./.;
in
{
  flake.nixosConfigurations."${hostname}" = inputs.nixpkgs.lib.nixosSystem {
    modules = with self.nixosModules; [
      self.nixosModules."${hostname}Configuration"
      self.nixosModules."${hostname}Hardware"
      self.nixosModules."${hostname}Disko"

      adguardhome
      preservation
      profileServer
      tailscale
      unbound
      (
        { config, ... }:
        {
          home-manager.users.${config.my.username}.imports = with self.homeModules; [
            profileServer
          ];
        }
      )
    ];
  };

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

      services.jellyfin = {
        enable = true;
        openFirewall = true;
        cacheDir = "/var/lib/jellyfin/cache";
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
            {
              directory = "/var/lib/jellyfin";
              user = "jellyfin";
              group = "jellyfin";
              mode = "0700";
            }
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
