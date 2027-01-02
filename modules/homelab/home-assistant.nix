{ ... }:
let
  service = "home-assistant";
  port = 8123;
in
{
  homelabServices.${service} = {
    title = "Home Assistant";
    description = "Home automation";
    icon = "${service}";
    dashboard = "Cloud";
    repo = "${service}/core";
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
          volumes = [ "${service}:/config" ];
          environment.TZ = "${config.my.timezone}";
          image = "ghcr.io/${service}/${service}:stable";
          extraOptions = [
            "--network=host"
            "--device=/dev/ttyUSB0:/dev/ttyUSB0"
          ];
        };
      };

    };
}
