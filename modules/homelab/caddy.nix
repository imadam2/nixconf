{ ... }:
let
  service = "caddy";
in
{
  flake.nixosModules.${service} =
    { config, ... }:
    let
      hl = config.homelab;
    in
    {
      networking.firewall = {
        allowedTCPPorts = [
          80
          443
        ];

        allowedUDPPorts = [
          80
          443
        ];
      };

      sops.secrets = {
        tjd-lol_api = {
          sopsFile = ../../secrets/homelab.yaml;
        };
        elpsy-moe_api = {
          sopsFile = ../../secrets/homelab.yaml;
        };
        cloudflare_email = {
          sopsFile = ../../secrets/homelab.yaml;
        };
      };

      services = {
        ${service} = {
          enable = true;
          user = "${hl.acme.user}";
          group = "${hl.acme.group}";
          virtualHosts = hl.caddy.virtualHosts;
        };
      };

      security.acme = {
        acceptTerms = true;
        defaults.email = "adamlucas1690@gmail.com"; # :)
        certs."${hl.domain}" = {
          group = "${hl.acme.group}";
          domain = "${hl.domain}";
          extraDomainNames = [ "*.${hl.domain}" ];
          dnsProvider = "cloudflare";
          dnsResolver = "1.1.1.1:53";
          dnsAuthoritativePropagationCheck = true;
          dnsRecursivePropagationCheck = true;
          environmentFile = config.sops.secrets.elpsy-moe_api.path;
        };
      };
    };
}
