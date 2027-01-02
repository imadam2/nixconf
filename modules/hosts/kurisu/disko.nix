{ self, ... }:
let
  hostname = baseNameOf ./.;
in
{
  flake.nixosModules."${hostname}Disko" = {
    disko.devices = self.lib.mkBtrfsDisko "/dev/sda";
  };
}
