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
      profileLaptop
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
      networking.hostName = "${hostname}";
    };
}
