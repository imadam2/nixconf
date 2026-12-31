{ self, inputs, ... }:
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
    { config, pkgs, ... }:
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
          package = inputs.nixpkgs-qbt.legacyPackages.${pkgs.stdenv.hostPlatform.system}.qbittorrent-nox;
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
                DisableAutoTMMByDefault = false;
                GlobalUPSpeedLimit = "0";
                LSDEnabled = false;
                MaxActiveDownloads = "7";
                MaxActiveTorrents = "-1";
                MaxActiveUploads = "-1";
                MaxConnections = "300";
                MaxConnectionsPerTorrent = "60";
                MaxUploads = "50";
                MaxUploadsPerTorrent = "8";
                PeXEnabled = false;
                Port = torrentPort;
                QueueingSystemEnabled = true;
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
