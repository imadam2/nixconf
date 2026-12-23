{ ... }:
{
  flake.lib.mkBtrfsDisko =
    device:
    let
      subvolume = mountpoint: {
        inherit mountpoint;
        mountOptions = [
          "noatime"
          "compress-force=zstd:2"
        ];
      };
    in
    {
      disk.main = {
        type = "disk";
        inherit device;
        content = {
          type = "gpt";
          partitions = {
            boot = {
              size = "512M";
              type = "EF00";
              content = {
                type = "filesystem";
                format = "vfat";
                mountpoint = "/boot";
              };
            };
            root = {
              size = "100%";
              content = {
                type = "btrfs";
                extraArgs = [ "-f" ];
                subvolumes = {
                  "@" = subvolume "/";
                  "@home" = subvolume "/home";
                  "@nix" = subvolume "/nix";
                  "@.snapshots" = subvolume "/.snapshots";
                };
              };
            };
          };
        };
      };
    };
}
