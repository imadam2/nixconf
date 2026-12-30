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
      "preservation"
      "tailscale"
      "unbound"
    ]
  );

  flake.nixosModules."${hostname}Configuration" =
    { pkgs, ... }:
    {
      networking = {
         = "${hostname}";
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
            "/var/lib/tailscale"
            "/var/lib/fwupd"
            "/var/lib/private/AdGuardHome"
            "/var/lib/unbound"
          ];
          files = [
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
