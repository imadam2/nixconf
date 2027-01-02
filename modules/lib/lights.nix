{ ... }:
{
  flake.nixosModules.lights =
    { config, pkgs, ... }:
    {
      sops.secrets.ha_token.owner = config.my.username;

      environment.systemPackages = [
        (pkgs.writeShellApplication {
          name = "lights";
          runtimeInputs = [
            pkgs.curl
            pkgs.libnotify
          ];
          text = ''
            token=$(cat ${config.sops.secrets.ha_token.path})

            curl -sf -m 5 -o /dev/null -X POST \
              -H "Authorization: Bearer $token" \
              -H "Content-Type: application/json" \
              -d "{\"entity_id\": \"$1\"}" \
              https://home-assistant.${config.my.domain}/api/services/homeassistant/toggle \
              || notify-send "Lights" "Couldn't reach Home Assistant"
          '';
        })
      ];
    };
}
