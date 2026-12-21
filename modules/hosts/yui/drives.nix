{
  ...
}:
let
  hostname = baseNameOf ./.;
in
{
  flake.nixosModules."${hostname}Drives" =
    { ... }:
    {
      services.zfs.autoScrub.enable = true;

      fileSystems = {
        "/mnt/nvme0" = {
          device = "tank/data";
          fsType = "zfs";
          options = [ "nofail" ];
        };

        "/mnt/nvme0/vms" = {
          device = "tank/data/vms";
          fsType = "zfs";
          options = [ "nofail" ];
        };

        "/mnt/nvme0/isos" = {
          device = "tank/data/isos";
          fsType = "zfs";
          options = [ "nofail" ];
        };
      };
    };
}
