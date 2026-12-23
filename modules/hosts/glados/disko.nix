{ self, ... }:
let
  hostname = baseNameOf ./.;
in
{
  flake.nixosModules."${hostname}Disko".disko.devices =
    self.lib.mkBtrfsDisko "/dev/disk/by-id/nvme-Patriot_M.2_P300_256GB_P300IBBB23122503548";
}
