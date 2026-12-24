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
    "caddy"
    "cloudflareDns"
    "glance"
    "homeassistant"
    "nfs"
    "profileServer"
    "shareUser"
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
        enableAllFirmware = true;
        graphics = {
          enable32Bit = true;
          enable = true;
          extraPackages = with pkgs; [
            intel-vaapi-driver
            libvdpau-va-gl
            intel-media-driver
          ];
        };
      };
    };
}
