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
      inputs.nixos-hardware.nixosModules.lenovo-thinkpad-x230

      preservation
      profileDesktop
      wifi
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
    { ... }:
    {
      networking = {
        hostName = "${hostname}";
        hostId = "716cee0b";
      };
      services.openssh = {
        enable = true;
        settings.PasswordAuthentication = false;
      };
    };
}
