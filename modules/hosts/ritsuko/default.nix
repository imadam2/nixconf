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

      inputs.sc0710.nixosModules.default
      profileDesktop
      obs
      (
        { config, ... }:
        {
          home-manager.users.${config.my.username}.imports = with self.homeModules; [
            discord
            obs
            profileDesktop
          ];
        }
      )
    ];
  };

  flake.nixosModules."${hostname}Configuration" =
    { config, lib, ... }:
    {
      topology.self = {
        name = "${hostname}";
        hardware.info = "Ryzen 2600 Capture PC";
      };

      networking.hostName = "${hostname}";

      powerManagement.cpuFreqGovernor = "performance";

      services = {
        openssh.enable = true;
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
