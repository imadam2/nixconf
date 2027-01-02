{ ... }:
let
  service = "uptime-kuma";
  port = 3001;
in
{
  homelabServices.${service} = {
    title = "Uptime Kuma";
    description = "Tells me if things are broken";
    dashboard = "Network";
    repo = "louislam/${service}";
    host = "kurisu";
    inherit port;
  };

  flake.nixosModules.${service} =
    { ... }:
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
        };
      };
    };
}
