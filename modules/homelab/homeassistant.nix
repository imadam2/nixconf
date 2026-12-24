{ ... }:
let
  service = "homeassistant";
  serviceAlt = "home-assistant";
  port = 8123;
in
{
  homelabServices.homeassistant = {
    title = "Home Assistant";
    description = "Home automation";
    icon = "home-assistant";
    dashboard = "Cloud";
    repo = "home-assistant/core";
    host = "kurisu";
    inherit port;
  };

  flake.nixosModules.${service} =
    { config, ... }:
    let
      hl = config.homelab;
    in
    {
      networking.firewall = {
        allowedUDPPorts = [
          port
        ];
        allowedTCPPorts = [
          port
        ];
      };

      virtualisation.oci-containers = {
        backend = "podman";
        containers.homeassistant = {
          volumes = [ "${serviceAlt}:/config" ];
          environment.TZ = "${config.my.timezone}";
          image = "ghcr.io/${serviceAlt}/${serviceAlt}:stable";
          extraOptions = [
            "--network=host"
            "--device=/dev/ttyUSB0:/dev/ttyUSB0"
          ];
        };
      };

    };
}
