{
  self,
  ...
}:
let
  hostname = baseNameOf ./.;
in
{
  flake.nixosConfigurations.${hostname} = self.lib.mkHost hostname (
    self.lib.profiles.server
    ++ [
      "adguardhome"
      "caddy"
      "cloudflareDns"
      "glance"
      "home-assistant"
      "nfs"
      "shareUser"
      "unifi"
      "uptime-kuma"
      "vaultwarden"
      "website"
    ]
  );

  flake.nixosModules."${hostname}Configuration" =
    { pkgs, ... }:
    {
      topology.self = {
        name = "${hostname}";
        hardware.info = "Mini secondary network and essential server";
      };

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
