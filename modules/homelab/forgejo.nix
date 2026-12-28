{ self, ... }:
let
  service = "forgejo";
  port = 3030;
in
{
  homelabServices.${service} = {
    title = "Forgejo";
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
        forgejo = {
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
                "catppuccin-latte-rosewater"
                "catppuccin-latte-flamingo"
                "catppuccin-latte-pink"
                "catppuccin-latte-mauve"
                "catppuccin-latte-red"
                "catppuccin-latte-maroon"
                "catppuccin-latte-peach"
                "catppuccin-latte-yellow"
                "catppuccin-latte-green"
                "catppuccin-latte-teal"
                "catppuccin-latte-sky"
                "catppuccin-latte-sapphire"
                "catppuccin-latte-blue"
                "catppuccin-latte-lavender"
                "catppuccin-frappe-rosewater"
                "catppuccin-frappe-flamingo"
                "catppuccin-frappe-pink"
                "catppuccin-frappe-mauve"
                "catppuccin-frappe-red"
                "catppuccin-frappe-maroon"
                "catppuccin-frappe-peach"
                "catppuccin-frappe-yellow"
                "catppuccin-frappe-green"
                "catppuccin-frappe-teal"
                "catppuccin-frappe-sky"
                "catppuccin-frappe-sapphire"
                "catppuccin-frappe-blue"
                "catppuccin-frappe-lavender"
                "catppuccin-macchiato-rosewater"
                "catppuccin-macchiato-flamingo"
                "catppuccin-macchiato-pink"
                "catppuccin-macchiato-mauve"
                "catppuccin-macchiato-red"
                "catppuccin-macchiato-maroon"
                "catppuccin-macchiato-peach"
                "catppuccin-macchiato-yellow"
                "catppuccin-macchiato-green"
                "catppuccin-macchiato-teal"
                "catppuccin-macchiato-sky"
                "catppuccin-macchiato-sapphire"
                "catppuccin-macchiato-blue"
                "catppuccin-macchiato-lavender"
                "catppuccin-mocha-rosewater"
                "catppuccin-mocha-flamingo"
                "catppuccin-mocha-pink"
                "catppuccin-mocha-mauve"
                "catppuccin-mocha-red"
                "catppuccin-mocha-maroon"
                "catppuccin-mocha-peach"
                "catppuccin-mocha-yellow"
                "catppuccin-mocha-green"
                "catppuccin-mocha-teal"
                "catppuccin-mocha-sky"
                "catppuccin-mocha-sapphire"
                "catppuccin-mocha-blue"
                "catppuccin-mocha-lavender"
              ];
            };
          };
        };
      };
    };
}
