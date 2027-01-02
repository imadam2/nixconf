{ self, ... }:
let
  service = "immich";
  port = 2283;
in
{
  homelabServices.${service} = {
    title = "Immich";
    description = "Self-hosted photo and video management";
    category = "Media";
    dashboard = "Media";
    repo = "${service}-app/${service}";
    host = "glados";
    inherit port;
  };

  flake.nixosModules.${service} =
    { config, pkgs, ... }:
    let
      hl = config.homelab;
    in
    {
      systemd.tmpfiles.rules = [ "d ${hl.mediaDir}/${service} 0775 ${service} ${hl.group} - -" ];

      users.users."${service}".extraGroups = [
        "video"
        "render"
      ];

      hardware.graphics = {
        enable = true;
        extraPackages = with pkgs; [
          intel-media-driver
        ];
      };

      sops.secrets = {
        "${service}_api" = {
          sopsFile = "${self}/secrets/homelab.yaml";
        };
      };

      services = {
        ${service} = {
          enable = true;
          group = hl.group;
          host = "0.0.0.0";
          openFirewall = true;
          mediaLocation = "${hl.mounts.cache}/media/${service}/photos";
          accelerationDevices = [
            "/dev/dri/renderD128"
          ];
        };
      };
    };
}
