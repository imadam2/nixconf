{ self, inputs, ... }:
let
  hostname = baseNameOf ./.;
in
{
  flake.nixosConfigurations.${hostname} = self.lib.mkHost hostname [
    "preservation"
    "profileDesktop"
    "wifi"
  ];

  flake.nixosModules."${hostname}Configuration" =
    { ... }:
    {
      imports = [
        inputs.nixos-hardware.nixosModules.lenovo-thinkpad-x230
      ];

      networking = {
        hostName = "${hostname}";
        hostId = "716cee0b";
      };
    };
}
