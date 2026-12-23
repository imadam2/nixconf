{ self, inputs, ... }:
let
  hostname = baseNameOf ./.;
in
{
  flake.nixosConfigurations.${hostname} = self.lib.mkHost hostname [
    "profileDesktop"
    "preservation"
  ];

  flake.nixosModules."${hostname}Configuration" =
    {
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
      };
    };
}
