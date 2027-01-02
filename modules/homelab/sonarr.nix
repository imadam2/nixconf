{ ... }:
let
  service = "sonarr";
  port = 8989;
in
{
  homelabServices.${service} = {
    title = "Sonarr";
    description = "TV show collection manager";
    category = "Media";
    dashboard = "Media";
    repo = "${service}/${service}";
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
