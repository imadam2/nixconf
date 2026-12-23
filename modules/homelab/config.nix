{ ... }:
{
  flake.nixosModules.homelabConfig =
    { config, lib, ... }:
    {
      options.homelab = {
        domain = lib.mkOption {
          type = lib.types.str;
          default = config.my.domain;
        };
        gladosIP = lib.mkOption {
          type = lib.types.str;
          default = "10.1.10.3";
        };
        akenoTS = lib.mkOption {
          type = lib.types.str;
          default = "100.92.194.93";
        };
        rootDir = lib.mkOption {
          type = lib.types.str;
          default = "/mnt/user";
        };
        appdataDir = lib.mkOption {
          type = lib.types.str;
          default = "${config.homelab.rootDir}/appdata";
        };
        mediaDir = lib.mkOption {
          type = lib.types.str;
          default = "${config.homelab.rootDir}/media";
        };
        storageDir = lib.mkOption {
          type = lib.types.str;
          default = "${config.homelab.rootDir}/storage";
        };
        user = lib.mkOption {
          type = lib.types.str;
          default = "share";
        };
        group = lib.mkOption {
          type = lib.types.str;
          default = "share";
        };
        acme.user = lib.mkOption {
          type = lib.types.str;
          default = "acme";
        };
        acme.group = lib.mkOption {
          type = lib.types.str;
          default = "acme";
        };
        caddy.virtualHosts = lib.mkOption {
          type = lib.types.attrsOf lib.types.attrs;
          default = { };
        };
        mounts = {
          slow = lib.mkOption {
            default = "/mnt/mergerfs_slow";
            type = lib.types.path;
          };
          cache = lib.mkOption {
            default = "/mnt/cache";
            type = lib.types.path;
          };
          merged = lib.mkOption {
            default = "/mnt/user";
            type = lib.types.path;
          };
        };
      };
    };
}
