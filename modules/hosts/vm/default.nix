{ self, inputs, ... }:
let
  hostname = baseNameOf ./.;
in
{
  flake.nixosConfigurations."${hostname}" = inputs.nixpkgs.lib.nixosSystem {
    modules = with self.nixosModules; [
      self.nixosModules."${hostname}Configuration"
      self.nixosModules."${hostname}Hardware"
      self.nixosModules."${hostname}Disko"

      profileDesktop
      preservation
      (
        { config, ... }:
        {
          home-manager.users.${config.my.username}.imports = with self.homeModules; [
            profileDesktop
          ];
        }
      )
    ];
  };

  flake.nixosModules."${hostname}Configuration" =
    {
      pkgs,
      lib,
      ...
    }:
    {
      networking = {
        hostName = "${hostname}";
        hostId = "778a0f05";
      };

      hardware.graphics.enable = true;

      services = {
        qemuGuest.enable = true;
        openssh.enable = true;
      };

      boot = {
        kernelPackages = lib.mkForce pkgs.linuxPackages_6_18;
        supportedFilesystems = [ "zfs" ];

        zfs = {
          forceImportRoot = true;
          devNodes = "/dev";
        };
      };
    };
}
