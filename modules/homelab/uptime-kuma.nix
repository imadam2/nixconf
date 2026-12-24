{ ... }:
let
  service = "uptime-kuma";
  port = 3001;
in
{
  homelabServices.uptime-kuma = {
    title = "Uptime Kuma";
    description = "Tells me if things are broken";
    dashboard = "Network";
    repo = "louislam/uptime-kuma";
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
