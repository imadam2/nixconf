{ self, ... }:
let
  service = "qbittorrent";
  port = 8080;
  torrentPort = 50000;
in
{
  homelabServices.qbittorrent = {
    title = "qBittorrent";
    description = "Torrent client";
    category = "Media";
    dashboard = "Media";
    repo = "qbittorrent/qbittorrent";
    host = "glados";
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
          torrentPort
        ];
        allowedTCPPorts = [
          torrentPort
        ];
      };

      sops.secrets = {
        qbittorrent_password = {
          sopsFile = "${self}/secrets/homelab.yaml";
        };
      };

      services = {
        ${service} = {
          enable = true;
          openFirewall = true;
          user = "${hl.user}";
          group = "${hl.group}";
          profileDir = "${hl.appdataDir}/${service}";
          serverConfig = {
            LegalNotice.Accepted = true;
            BitTorrent = {
              Session = {
                AddTorrentStopped = false;
                BTProtocol = "TCP";
                DHTEnabled = false;
                DsableAutoTMMByDefault = false;
                LSDEnabled = false;
                GlobalUPSpeedLimit = "0";
                MaxActiveDownloads = "10";
                MaxActiveTorrents = "20";
                MaxActiveUploads = "20";
                MaxConnections = "800";
                MaxConnectionsPerTorrent = "200";
                MaxUploads = "100";
                MaxUploadsPerTorrent = "20";
                PeXEnabled = false;
                Port = torrentPort;
                QueueingSystemEnabled = false;
                uTPMixedMode = "Proportional";
                uTPRateLimited = true;
              };
            };
            Preferences = {
              General.Locale = "en";
              User = hl.user;
              Group = hl.group;
              Downloads = {
                SavePath = "${hl.mediaDir}/torrents";
              };
              WebUI = {
                Username = "adam";
                Password_PBKDF2 = "@ByteArray(yY2ev2x39V1reCALLZCK1Q==:zA73cEWzLqZAmeJAZY+It0bYOAHK8Cjdk7LYs1wtvQo39855fSMIRSwYawFwPRwb7zO+CVU5tG0vYivYAVcGIw==)";
                ServerDomains = "${hl.domain}";
                HostHeaderValidation = false;
              };
            };
          };
        };
      };
    };
}
