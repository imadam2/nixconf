{ ... }:
let
  service = "radarr";
  port = 7878;
in
{
  homelabServices.radarr = {
    title = "Radarr";
    description = "Movie collection manager";
    category = "Media";
    dashboard = "Media";
    repo = "radarr/radarr";
    host = "glados";
    inherit port;
  };

  flake.nixosModules.${service} =
    { config, ... }:
    let
      hl = config.homelab;
    in
    {
      services = {
        ${service} = {
          enable = true;
          openFirewall = true;
          user = hl.user;
          group = hl.group;
          dataDir = "${hl.appdataDir}/${service}";
        };
      };
    };
}
