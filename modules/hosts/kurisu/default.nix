{
  lib,
  self,
  inputs,
  ...
}:
let
  hostname = baseNameOf ./.;
in
{
  flake.nixosConfigurations.${hostname} = self.lib.mkHost hostname [
    "adguardhome"
    "caddy"
    "caddyVhosts"
    "glance"
    "homeassistant"
    "nfs"
    "profileServer"
    "shareUser"
    "unbound"
    "unifi"
    "uptime-kuma"
    "vaultwarden"
  ];

  flake.nixosModules."${hostname}Configuration" =
    { pkgs, ... }:
    {
      topology.self = {
        name = "${hostname}";
        hardware.info = "Mini secondary network and essential server";
      };

      networking.hostName = "${hostname}";

      boot.kernelParams = [
        "i915.enable_rc6=1"
        "i915.enable_fbc=1"
      ];

      powerManagement = {
        enable = true;
        cpuFreqGovernor = "performance";
      };

      hardware = {
        cpu.intel.updateMicrocode = true;
        graphics = {
          enable = true;
          extraPackages = with pkgs; [
            intel-vaapi-driver
            libvdpau-va-gl
            intel-media-driver
          ];
          enable32Bit = true;
        };
        enableAllFirmware = true;
      };
    };
}
