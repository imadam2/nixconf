{ self, inputs, ... }:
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
    {
      ...
    }:
    {
      networking = {
        hostId = "778a0f05";
      };

      hardware.graphics.enable = true;

      services = {
        qemuGuest.enable = true;
      };
    };
}
