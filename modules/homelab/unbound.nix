{ ... }:
let
  service = "unbound";
  port = 5335;
in
{
  homelabServices.${service} = {
    title = "Unbound";
    description = "DNS Resolver";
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

      services = {
        ${service} = {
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
                  "9.9.9.9@853#dns.quad9.net"
                  "149.112.112.112@853#dns.quad9.net"
                ];
              }
            ];
          };
        };
      };
    };
}
