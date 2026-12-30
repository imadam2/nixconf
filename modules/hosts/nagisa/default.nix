{
  self,
  ...
}:
let
  hostname = baseNameOf ./.;
in
{
  flake.nixosConfigurations.${hostname} = self.lib.mkHost hostname (
    self.lib.profiles.desktop
    ++ [
      "preservation"
    ]
  );

  flake.nixosModules."${hostname}Configuration" =
    { pkgs, ... }:
    {
      networking = {
        hostId = "dda76b6f";
      };

      topology.self = {
        name = "${hostname}";
        hardware.info = "thingy";
      };

      preservation = {
        enable = true;
        preserveAt."/persist" = {
          directories = [
            "/var/lib/fwupd"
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
