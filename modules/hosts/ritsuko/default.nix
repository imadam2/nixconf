{
  self,
  inputs,
  ...
}:
let
  hostname = baseNameOf ./.;
in
{
  flake.nixosConfigurations.${hostname} = self.lib.mkHost hostname [
    "discord"
    "obs"
    "osu"
    "profileDesktop"
  ];

  flake.nixosModules."${hostname}Configuration" =
    { config, lib, ... }:
    {
      imports = [
        inputs.sc0710.nixosModules.default
      ];
      topology.self = {
        name = "${hostname}";
        hardware.info = "Ryzen 2600 Capture PC";
      };

      networking.hostName = "${hostname}";

      powerManagement.cpuFreqGovernor = "performance";

      services = {
        hypridle.enable = lib.mkForce false;
        xserver.videoDrivers = [ "nvidia" ];
      };

      systemd = {
        targets = {
          sleep.enable = false;
          suspend.enable = false;
          hibernate.enable = false;
          hybrid-sleep.enable = false;
        };
      };

      hardware = {
        sc0710.enable = true;
        cpu.amd.updateMicrocode = true;
        graphics = {
          enable = true;
          enable32Bit = true;
        };
        nvidia = {
          open = false;
          modesetting.enable = true;
          package = config.boot.kernelPackages.nvidiaPackages.legacy_580;
        };
      };
    };
}
