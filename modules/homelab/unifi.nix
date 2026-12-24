{ ... }:
let
  service = "unifi";
  port = 8443;
in
{
  homelabServices.unifi = {
    title = "Unifi Controller";
    description = "Controller for Ubiquiti products";
    icon = "ubiquiti-unifi";
    dashboard = "Network";
    host = "kurisu";
    inherit port;
    scheme = "https";
    insecure = true;
  };

  flake.nixosModules.${service} =
    { config, ... }:
    {
      services = {
        ${service} = {
          enable = true;
          openFirewall = true;
        };
      };

    };
}
