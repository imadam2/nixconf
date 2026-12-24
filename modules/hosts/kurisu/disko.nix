{ self, inputs, ... }:
let
  hostname = baseNameOf ./.;
in
{
  flake.nixosModules."${hostname}Disko" = {
    imports = [ inputs.disko.nixosModules.disko ];
    disko.devices = self.lib.mkBtrfsDisko "/dev/sda";
  };
}
