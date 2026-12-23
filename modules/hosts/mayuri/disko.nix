{ self, ... }:
let
  hostname = baseNameOf ./.;
in
{
  flake.nixosModules."${hostname}Disko".disko.devices = self.lib.mkBtrfsDisko "/dev/nvme0n1";
}
