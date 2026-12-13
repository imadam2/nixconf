{ ... }:
let
  port = 5335;
in
{
  flake.nixosModules.unbound =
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

      services = {
        unbound = {
          enable = true;
          settings = {
            server = {
              port = port;
              local-zone = "\"${hl.domain}.\" transparent";
              do-ip4 = true;
              do-ip6 = false;
              prefetch = true;
              num-threads = 2;
              interface = [
                "127.0.0.1"
                "::1"
              ];
              access-control = [
                "127.0.0.0/8 allow"
                "::1/128 allow"
              ];
            };
            forward-zone = [
              {
                name = ".";
                forward-tls-upstream = true;
                forward-addr = [
                  "1.1.1.1@853#cloudflare-dns.com"
                  "1.0.0.1@853#cloudflare-dns.com"
                ];
              }
            ];
          };
        };
      };
    };
}
