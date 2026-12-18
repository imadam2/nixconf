{ ... }:
{
  flake.nixosModules.wifi =
    { config, ... }:
    {
      sops = {
        secrets.wifi_ssid = { };
        secrets.wifi_psk = { };

        templates."wifi.env".content = ''
          WIFI_SSID="${config.sops.placeholder.wifi_ssid}"
          WIFI_PSK="${config.sops.placeholder.wifi_psk}"
        '';
      };

      networking.networkmanager = {
        enable = true;

        ensureProfiles = {
          environmentFiles = [ config.sops.templates."wifi.env".path ];

          profiles.home = {
            ipv4.method = "auto";
            connection = {
              id = "home";
              type = "wifi";
              autoconnect = true;
            };

            wifi = {
              ssid = "$WIFI_SSID";
              mode = "infrastructure";
            };

            wifi-security = {
              key-mgmt = "wpa-psk";
              psk = "$WIFI_PSK";
            };

          };
        };
      };
    };
}
