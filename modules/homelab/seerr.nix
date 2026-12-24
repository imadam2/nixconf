{ ... }:
let
  service = "seerr";
  port = 5055;
in
{
  homelabServices.seerr = {
    title = "Seerr";
    description = "Media request and discovery manager";
    category = "Media";
    dashboard = "Media";
    repo = "seerr-team/seerr";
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
