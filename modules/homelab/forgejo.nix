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

      services.forgejo = {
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
          server = {
            DOMAIN = domain;
            ROOT_URL = "https://${domain}/";
            SSH_DOMAIN = "glados.${hl.domain}";
            HTTP_ADDR = "0.0.0.0";
            HTTP_PORT = port;
            SSH_PORT = head config.services.openssh.ports;
          };
        };
      };
    };
}
