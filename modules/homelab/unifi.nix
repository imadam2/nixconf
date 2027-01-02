{ ... }:
let
  service = "unifi";
  port = 8443;
in
{
  homelabServices.${service} = {
    title = "Unifi Controller";
    description = "Controller for Ubiquiti products";
    icon = "ubiquiti-${service}";
    dashboard = "Network";
    host = "kurisu";
    scheme = "https";
    insecure = true;
    inherit port;
  };

  flake.nixosModules.${service} =
    { ... }:
    {
      services = {
        ${service} = {
          enable = true;
          openFirewall = true;
        };
      };

    };
}
