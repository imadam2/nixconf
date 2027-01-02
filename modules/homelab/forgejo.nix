{ self, ... }:
let
  service = "forgejo";
  port = 3030;
in
{
  homelabServices.${service} = {
    title = "Git";
    description = "Git hosting";
    dashboard = "Cloud";
    host = "glados";
    url = "https://git.imadam.xyz";
    inherit port;
  };

  flake.nixosModules.${service} =
    { config, lib, ... }:
    let
      inherit (lib.lists) head;
      hl = config.homelab;
      domain = "${service}.${hl.domain}";
    in
    {
      networking.firewall.allowedTCPPorts = [ port ];
      environment.systemPackages = [ config.services.forgejo.package ];

      systemd.tmpfiles.rules = [
        "d /var/lib/forgejo 0750 forgejo forgejo -"
        "d /var/lib/forgejo/custom 0750 forgejo forgejo -"
        "d ${hl.appdataDir}/${service} 0750 forgejo forgejo -"
        "d ${hl.appdataDir}/${service}/repositories 0750 forgejo forgejo -"
        "d ${hl.appdataDir}/${service}/lfs 0750 forgejo forgejo -"
        "d ${hl.appdataDir}/${service}/dump 0750 forgejo forgejo -"
      ];

      sops.secrets.forgejo_tunnel.sopsFile = "${self}/secrets/homelab.yaml";

      services = {
        cloudflared = {
          enable = true;
          tunnels."ca53eb10-c870-4f39-9d2f-b761959dbdc9" = {
            credentialsFile = config.sops.secrets.forgejo_tunnel.path;
            ingress."git.imadam.xyz" = "http://localhost:3030";
            default = "http_status:404";
          };
        };

        ${service} = {
          enable = true;
          database.type = "sqlite3";
          repositoryRoot = "${hl.appdataDir}/${service}/repositories";
          lfs = {
            enable = true;
            contentDir = "${hl.appdataDir}/${service}/lfs";
          };
          dump = {
            enable = true;
            interval = "daily";
            backupDir = "${hl.appdataDir}/${service}/dump";
          };
          settings = {
            service.DISABLE_REGISTRATION = true;
            session.COOKIE_SECURE = true;
            openid.ENABLE_OPENID_SIGNIN = false;
            server = {
              DOMAIN = "git.imadam.xyz";
              ROOT_URL = "https://git.imadam.xyz/";
              SSH_DOMAIN = "glados.${hl.domain}";
              HTTP_ADDR = "0.0.0.0";
              HTTP_PORT = port;
              SSH_PORT = head config.services.openssh.ports;
            };
            ui = {
              DEFAULT_THEME = "catppuccin-mocha-flamingo";
              THEMES = lib.concatStringsSep "," [
                "catppuccin-mocha-lavender"
              ];
            };
          };
        };
      };
    };
}
