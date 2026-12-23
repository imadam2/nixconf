{ self, ... }:
let
  hostname = baseNameOf ./.;
in
{
  flake.nixosModules."${hostname}Disko".disko.devices = self.lib.mkZfsDisko "/dev/nvme0n1";
}
