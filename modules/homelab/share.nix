{ self, ... }:
{
  flake.nixosModules.share =
    { config, ... }:
    let
      hl = config.homelab;

      share = path: {
        inherit path;
        browseable = "yes";
        "read only" = "no";
        "guest ok" = "no";
      };
    in
    {
      networking.firewall = {
        allowedUDPPorts = [ 2049 ];
        allowedTCPPorts = [ 2049 ];
      };

      fileSystems."/export/share" = {
        device = "${hl.mounts.merged}";
        fsType = "none";
        options = [ "bind" ];
      };

      sops.secrets.samba_username_map = {
        sopsFile = "${self}/secrets/homelab.yaml";
        restartUnits = [ "samba-smbd.service" ];
      };

      users.users.smbuser = {
        isNormalUser = true;
        description = "Samba user";
        extraGroups = [ hl.group ];
      };

      services = {
        nfs.server = {
          enable = true;
          exports = ''
            /export/share 10.1.0.0/16(rw,sync,nohide,insecure,fsid=0,no_subtree_check)
          '';
        };

        samba = {
          enable = true;
          openFirewall = true;
          settings = {
            global = {
              workgroup = "WORKGROUP";
              security = "user";
              interfaces = "lo enp4s0";
              "bind interfaces only" = "yes";
              browseable = "yes";
              "client min protocol" = "core";
              "server min protocol" = "SMB2";
              "passwd program" = "/run/wrappers/bin/passwd %u";
              "username map" = config.sops.secrets.samba_username_map.path;
            };
            media = share hl.mediaDir;
            storage = share hl.storageDir;
            backup = share "${hl.storageDir}/Backup";
          };
        };

        samba-wsdd.enable = true;

        avahi = {
          enable = true;
          publish = {
            enable = true;
            userServices = true;
          };
        };
      };
    };
}
