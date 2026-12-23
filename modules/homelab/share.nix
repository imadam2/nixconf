{ ... }:
{
  flake.nixosModules.share =
    { config, ... }:
    let
      hl = config.homelab;
    in
    {
      networking.firewall = {
        allowedUDPPorts = [
          139
          445
          2049
        ];
        allowedTCPPorts = [
          139
          445
          2049
        ];
      };

      fileSystems."/export/share" = {
        device = "/mnt/user";
        fsType = "none";
        options = [ "bind" ];
      };

      services = {
        nfs = {
          server = {
            enable = true;
            exports = ''
              /export/share 10.1.0.0/16(rw,sync,nohide,insecure,fsid=0,no_subtree_check)
            '';
          };
        };

        samba = {
          enable = true;
          settings = {
            global = {
              workgroup = "WORKGROUP";
              security = "user";
              interfaces = "lo enp4s0";
              "browseable" = "yes";
              "client min protocol" = "core";
              "server min protocol" = "SMB2";
              "passwd program" = "/run/wrappers/bin/passwd %u";
              "ntlm auth" = "yes";
              "bind interfaces only" = "yes";
            };
            media = {
              path = "${hl.mediaDir}";
              writeable = "true";
              browseable = "yes";
              "read only" = "yes";
              "guest ok" = "no";
            };
            storage = {
              path = "${hl.storageDir}";
              writeable = "true";
              browseable = "yes";
              "read only" = "no";
              "guest ok" = "no";
            };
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
