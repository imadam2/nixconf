{ ... }:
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
    inherit port;
  };

  flake.nixosModules.${service} =
    { config, ... }:
    let
      hl = config.homelab;
      domain = "${service}.${hl.domain}";
    in
    {

      networking.firewall.allowedTCPPorts = [ port ];
      environment.systemPackages = [ config.services.forgejo.package ];

      services.forgejo = {
        enable = true;
        stateDir = "${hl.appdataDir}/${service}";
        user = hl.user;
        group = hl.group;
        lfs.enable = true;
        database.type = "sqlite3";
        dump = {
          enable = true;
          interval = "daily";
        };
        settings = {
          server = {
            DOMAIN = domain;
            ROOT_URL = "https://${domain}/";
            SSH_DOMAIN = "glados.${hl.domain}";
            HTTP_ADDR = "0.0.0.0";
            HTTP_PORT = port;
          };
          service.DISABLE_REGISTRATION = true;
          session.COOKIE_SECURE = true;
        };
      };

    };
}
