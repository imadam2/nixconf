{ ... }:
let
  service = "seerr";
  port = 5055;
in
{
  homelabServices.${service} = {
    title = "Seerr";
    description = "Media request and discovery manager";
    category = "Media";
    dashboard = "Media";
    repo = "${service}-team/${service}";
    host = "glados";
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
