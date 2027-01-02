{ ... }:
let
  service = "jellyfin";
  port = 8096;
in
{
  homelabServices.${service} = {
    title = "Jellyfin";
    description = "The Free Software Media System";
    category = "Media";
    dashboard = "Media";
    repo = "${service}/${service}";
    host = "glados";
    inherit port;
  };
  homelabServices.jfpub = {
    host = "glados";
    inherit port;
  };

  flake.nixosModules.${service} =
    { config, pkgs, ... }:
    let
      hl = config.homelab;
    in
    {
      services = {
        ${service} = {
          enable = true;
          openFirewall = true;
          dataDir = "${hl.appdataDir}/${service}";
          cacheDir = "${hl.appdataDir}/${service}/config/cache";
          configDir = "${hl.appdataDir}/${service}/config";
          logDir = "${hl.appdataDir}/${service}/config/log";
          user = hl.user;
          group = hl.group;
        };
      };

      hardware.graphics = {
        enable = true;
        extraPackages = with pkgs; [
          intel-media-driver
          libva-vdpau-driver
          intel-compute-runtime
          vpl-gpu-rt
          intel-ocl
        ];
      };

      systemd = {
        services.${service}.environment.LIBVA_DRIVER_NAME = "iHD";
        tmpfiles.rules = [
          "d ${hl.appdataDir}/${service} 0775 ${hl.user} ${hl.group} -"
          "d ${hl.mediaDir}/movies 0775 ${hl.user} ${hl.group} -"
          "d ${hl.mediaDir}/shows 0775 ${hl.user} ${hl.group} -"
        ];
      };

      environment.sessionVariables = {
        LIBVA_DRIVER_NAME = "iHD";
      };

      nixpkgs.overlays = [
        (final: prev: {
          "${service}-web" = prev."${service}-web".overrideAttrs (
            finalAttrs: previousAttrs: {
              installPhase = ''
                runHook preInstall
                sed -i "s#</head>#<script src=\"configurationpage?name=skip-intro-button.js\"></script></head>#" dist/index.html
                mkdir -p $out/share
                cp -a dist $out/share/"${service}-web"
                runHook postInstall
              '';
            }
          );
        })
      ];
    };
}
