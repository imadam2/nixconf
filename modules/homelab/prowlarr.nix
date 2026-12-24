{ ... }:
let
  service = "prowlarr";
  port = 9696;
in
{
  homelabServices.prowlarr = {
    title = "Prowlarr";
    description = "PVR indexer";
    category = "Media";
    dashboard = "Media";
    repo = "prowlarr/prowlarr";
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
