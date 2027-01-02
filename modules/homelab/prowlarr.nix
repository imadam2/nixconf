{ ... }:
let
  service = "prowlarr";
  port = 9696;
in
{
  homelabServices.${service} = {
    title = "Prowlarr";
    description = "PVR indexer";
    category = "Media";
    dashboard = "Media";
    repo = "${service}/${service}";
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
