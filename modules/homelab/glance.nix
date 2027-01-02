{
  config,
  self,
  lib,
  ...
}:
let
  service = "glance";
  port = 8090;
  deployed = lib.concatMap (s: s.features or [ ]) (lib.attrValues self.nixosConfigurations);
  shown = lib.filterAttrs (
    name: _: lib.elem name deployed || !(self.nixosModules ? ${name})
  ) config.homelabServices;
in
{
  homelabServices.${service} = {
    title = "Glance";
    description = "Landing page";
    repo = "${service}app/${service}";
    host = "kurisu";
    inherit port;
  };

  flake.nixosModules.${service} =
    { config, ... }:
    let
      hl = config.homelab;

      sites =
        group:
        lib.mapAttrsToList (name: s: {
          title = s.title;
          url = if s.url != null then s.url else "https://${name}.${hl.domain}";
          icon = "sh:${s.icon}";
        }) (lib.filterAttrs (_: s: s.dashboard == group) shown);

      releases = [
      ]
      ++ lib.filter (r: r != null) (lib.mapAttrsToList (_: s: s.repo) shown);
    in
    {
      stylix.targets.${service}.enable = false;

      sops.secrets."${service}_env".sopsFile = "${self}/secrets/homelab.yaml";

      services."${service}" = {
        environmentFile = config.sops.secrets."${service}_env".path;
        enable = true;
        openFirewall = true;
        settings = {
          server = {
            host = "0.0.0.0";
            port = port;
          };
          theme = {
            background-color = "240 21 15";
            contrast-multiplier = 1.2;
            primary-color = "217 92 83";
            positive-color = "115 54 76";
            negative-color = "347 70 65";
          };

          pages = [
            {
              name = "Home";
              columns = [
                {
                  size = "small";
                  widgets = [
                    {
                      type = "group";
                      widgets = [
                        {
                          type = "custom-api";
                          title = "Day";
                          body-type = "string";
                          skip-json-validation = true;
                          cache = "1s";
                          template = ''
                            {{ $localTime := now }}
                            {{ $secondsPerDay := 86400 }}
                            {{ $elapsedSeconds := add (mul $localTime.Hour 3600) (mul $localTime.Minute 60) | add $localTime.Second }}
                            {{ $dayProgress := div (mul $elapsedSeconds 100.0) $secondsPerDay }}

                            {{ $gradient := "" }}
                            {{ if lt $dayProgress 10.0 }}
                              {{ $gradient = "#70a1ff" }}
                            {{ else if lt $dayProgress 25.0 }}
                              {{ $gradient = "#ff6b6b, #70a1ff" }}
                            {{ else if lt $dayProgress 50.0 }}
                              {{ $gradient = "#ff6b6b, #f8e71c, #7ed6df" }}
                            {{ else }}
                              {{ $gradient = "#ff6b6b, #f8e71c, #7ed6df, #70a1ff" }}
                            {{ end }}

                            <div style="font-family: sans-serif; text-align: center;">
                              <div style="width: 100%; height: 12px; background: #23262F; border:1px solid gray; border-radius: 10px; overflow: hidden;">
                                <div style="
                                  height: 100%;
                                  width: {{ $dayProgress }}%;
                                  background: linear-gradient(90deg, {{ $gradient }});
                                "></div>
                              </div>
                              <div class="size-h1" style="margin-top: 6px;">{{ printf "%.2f" $dayProgress }}% of the day has passed</div>
                            </div>
                          '';
                        }
                        {
                          type = "custom-api";
                          title = "Month";
                          body-type = "string";
                          skip-json-validation = true;
                          cache = "1s";
                          template = ''
                            {{ $localTime := now }}

                            {{ $month := $localTime.Month }}
                            {{ $dayOfMonth := $localTime.Day }}

                            {{ $secondsToday := add (mul $localTime.Hour 3600) (mul $localTime.Minute 60) | add $localTime.Second }}
                            {{ $fractionOfDay := div $secondsToday 86400.0 }}

                            {{ $daysInMonth := 31 }}
                            {{ if eq $month 2 }} {{ $daysInMonth = 28 }} {{ end }}
                            {{ if or (eq $month 4) (eq $month 6) (eq $month 9) (eq $month 11) }} {{ $daysInMonth = 30 }} {{ end }}

                            {{ $daysElapsed := add (sub $dayOfMonth 1) $fractionOfDay }}
                            {{ $monthProgress := mul (div $daysElapsed $daysInMonth) 100.0 }}

                            {{ $gradient := "" }}
                            {{ if lt $monthProgress 10.0 }}
                              {{ $gradient = "#70a1ff" }}
                            {{ else if lt $monthProgress 25.0 }}
                              {{ $gradient = "#ff6b6b, #70a1ff" }}
                            {{ else if lt $monthProgress 50.0 }}
                              {{ $gradient = "#ff6b6b, #f8e71c, #7ed6df" }}
                            {{ else }}
                              {{ $gradient = "#ff6b6b, #f8e71c, #7ed6df, #70a1ff" }}
                            {{ end }}

                            <div style="font-family: sans-serif; text-align: center;">
                              <div style="width: 100%; height: 12px; background: #23262F; border:1px solid gray; border-radius: 10px; overflow: hidden;">
                                <div style="
                                  height: 100%;
                                  width: {{ $monthProgress }}%;
                                  background: linear-gradient(90deg, {{ $gradient }});
                                "></div>
                              </div>
                              <div class="size-h1" style="margin-top: 6px;">{{ printf "%.2f" $monthProgress }}% of the month has passed</div>
                            </div>
                          '';
                        }
                        {
                          type = "custom-api";
                          title = "Year";
                          body-type = "string";
                          skip-json-validation = true;
                          cache = "1s";
                          template = ''
                            {{ $localTime := now }}

                            {{ $secondsToday := add (mul $localTime.Hour 3600) (mul $localTime.Minute 60) | add $localTime.Second }}
                            {{ $dayOfYear := $localTime.YearDay }}
                            {{ $secondsElapsed := add (mul (sub $dayOfYear 1) 86400) $secondsToday }}

                            {{ $totalSecondsInYear := mul 365 86400 }}
                            {{ $yearProgress := div (mul $secondsElapsed 100.0) $totalSecondsInYear }}

                            {{ $gradient := "" }}
                            {{ if lt $yearProgress 10.0 }}
                              {{ $gradient = "#70a1ff" }}
                            {{ else if lt $yearProgress 25.0 }}
                              {{ $gradient = "#ff6b6b, #70a1ff" }}
                            {{ else if lt $yearProgress 50.0 }}
                              {{ $gradient = "#ff6b6b, #f8e71c, #7ed6df" }}
                            {{ else }}
                              {{ $gradient = "#ff6b6b, #f8e71c, #7ed6df, #70a1ff" }}
                            {{ end }}

                            <div style="font-family: sans-serif; text-align: center;">
                              <div style="width: 100%; height: 12px; background: #23262F; border:1px solid gray; border-radius: 10px; overflow: hidden;">
                                <div style="
                                  height: 100%;
                                  width: {{ $yearProgress }}%;
                                  background: linear-gradient(90deg, {{ $gradient }});
                                "></div>
                              </div>
                              <div class="size-h1" style="margin-top: 6px;">{{ printf "%.2f" $yearProgress }}% of the year has passed</div>
                            </div>
                          '';
                        }
                      ];
                    }
                    {
                      type = "clock";
                      hour-format = "24h";
                      timezones = [
                        {
                          timezone = "Europe/Belfast";
                          label = "Home";
                        }
                      ];
                    }
                    {
                      type = "calendar";
                    }
                  ];
                }
                {
                  size = "full";
                  widgets = [
                    {
                      type = "search";
                      autofocus = true;
                    }
                    {
                      type = "server-stats";
                      servers = [
                        {
                          type = "remote";
                          name = "glados";
                          url = "http://${hl.gladosIP}:27973";
                        }
                        {
                          type = "local";
                          name = "kurisu";
                          mountpoints = {
                            "/" = {
                              name = "Root";
                            };
                          };
                        }
                      ];
                    }
                    {
                      type = "monitor";
                      title = "Media";
                      sites = sites "Media";
                    }
                    {
                      type = "monitor";
                      title = "Cloud";
                      sites = sites "Cloud";
                    }
                    {
                      type = "monitor";
                      title = "Network";
                      sites = sites "Network";
                    }
                  ];
                }
                {
                  size = "small";
                  widgets = [
                    {
                      type = "releases";
                      token = "\${GITHUB_TOKEN}";
                      show-source-icon = true;
                      repositories = releases;
                    }
                  ];
                }
              ];
            }
          ];
        };
      };

    };
}
