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
              /export/share 10.1.10.0/24(rw,sync,nohide,insecure,fsid=0,no_subtree_check)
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
              "server min protocol" = "core";
              "passwd program" = "/run/wrappers/bin/passwd %u";
              "lanman auth" = "yes";
              "client lanman auth" = "yes";
              "client plaintext auth" = "yes";
              "ntlm auth" = "yes";
              "bind interfaces only" = "yes";
            };
            media = {
              path = "${hl.mediaDir}";
              writeable = "true";
              browseable = "yes";
              "read only" = "yes";
              "guest ok" = "yes";
              "guest account" = "ye";
            };
            storage = {
              path = "${hl.storageDir}";
              writeable = "true";
              browseable = "yes";
              "read only" = "no";
              "guest ok" = "yes";
              "guest account" = "ye";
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
