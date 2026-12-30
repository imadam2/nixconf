{ self, inputs, ... }:
let
  hostname = baseNameOf ./.;
in
{
  flake.nixosConfigurations.${hostname} = self.lib.mkHost hostname (
    self.lib.profiles.desktop
    ++ [
      "preservation"
      "wifi"
    ]
  );

  flake.nixosModules."${hostname}Configuration" =
    { ... }:
    {
      imports = [
        inputs.nixos-hardware.nixosModules.lenovo-thinkpad-x230
      ];

      networking = {
        hostId = "716cee0b";
      };
    };
}
