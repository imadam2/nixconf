{ self, ... }:
let
  service = "slskd";
  port = 5030;
  ports = 5031;
in
{
  homelabServices.slskd = {
    title = "Slskd";
    description = "Web-based Soulseek client";
    category = "Media";
    dashboard = "Media";
    repo = "slskd/slskd";
    host = "glados";
    inherit port;
  };

  flake.nixosModules.${service} =
    { config, ... }:
    let
      hl = config.homelab;
    in
    {
      networking.firewall = {
        allowedUDPPorts = [
          port
          ports
        ];
        allowedTCPPorts = [
          port
          ports
        ];
      };

      sops.secrets = {
        slskd = {
          sopsFile = "${self}/secrets/homelab.yaml";
        };
      };

      services = {
        ${service} = {
          enable = true;
          domain = "${service}.${hl.domain}";
          user = hl.user;
          group = hl.group;
          environmentFile = "${config.sops.secrets.slskd.path}";
          settings = {
            shares.directories = [
              "${hl.mediaDir}/Music/share"
            ];
            directories.downloads = "${hl.mediaDir}/Music/downloads";
          };
          nginx.listen = [
            {
              addr = config.homelab.gladosIP;
              port = 4343;
              ssl = true;
            }
            {
              addr = config.homelab.gladosIP;
              port = 1488;
            }
          ];
        };
      };
    };
}
