{ ... }:
let
  service = "syncthing";
  port = 8384;
in
{
  homelabServices.${service} = {
    title = "Syncthing";
    description = "Syncs things";
    dashboard = "Cloud";
    host = "glados";
    repo = "${service}/${service}";
    inherit port;
  };

  flake.nixosModules.${service} =
    { config, ... }:
    let
      hl = config.homelab;
    in
    {
      systemd.tmpfiles.rules = [
        "d ${hl.storageDir}/Notes 0775 ${hl.user} ${hl.group} - -"
      ];

      networking.firewall = {
        allowedUDPPorts = [
          port
        ];
        allowedTCPPorts = [
          port
        ];
      };

      services = {
        syncthing = {
          enable = true;
          user = hl.user;
          dataDir = "${hl.appdataDir}/${service}";
          configDir = "${hl.appdataDir}/${service}/config";
          guiAddress = "${config.homelab.gladosIP}:${toString port}";
          openDefaultPorts = true;
          settings = {
            devices = {
              "kagura" = {
                id = "EJXVF3G-XBWMYZT-WIX3AZA-37FCW6M-HZBXZGE-HJNRESR-NMX67SI-CHN6FAO";
                autoAcceptFolders = true;
              };
              "mayuri" = {
                id = "LUWLTCC-GRPZW7H-OQWX6AU-ZCFFFO6-HWH6FTC-PIIZITI-YPT4MNQ-GCSLCAG";
                autoAcceptFolders = true;
              };
              "misato" = {
                id = "4TIZGOT-CPJ47IF-MDUELV4-5NOGKKY-YFPTSNQ-EDM54NG-LY2OT7T-KITLXAM";
                autoAcceptFolders = true;
              };
            };
            options = {
              globalAnnounceEnabled = true;
              relaysEnabled = true;
              urAccepted = -1;
            };

            folders = {
              "Notes" = {
                id = "notes";
                path = "${hl.storageDir}/Notes";
                label = "Notes";
                devices = [
                  "kagura"
                  "mayuri"
                  "misato"
                ];
              };
            };
          };
        };
      };
    };
}
