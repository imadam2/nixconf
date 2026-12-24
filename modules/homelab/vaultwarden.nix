{ ... }:
let
  service = "vaultwarden";
  port = 8000;
in
{
  homelabServices.vaultwarden = {
    title = "Vaultwarden";
    description = "Password manager";
    dashboard = "Cloud";
    repo = "dani-garcia/vaultwarden";
    host = "kurisu";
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
        ];
        allowedTCPPorts = [
          port
        ];
      };

      services = {
        ${service} = {
          enable = true;
          dbBackend = "sqlite";
          config = {
            DOMAIN = "https://${service}.${hl.domain}";
          };
        };
      };

    };
}
