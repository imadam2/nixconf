{ config, self, ... }:
let
  service = "caddy";
  services' = config.homelabServices;
in
{
  homelabServices.caddy = {
    title = "Caddy";
    description = "Reverse Proxy";
  };
  homelabServices.opnsense = {
    title = "OPNSense";
    dashboard = "Network";
    host = "10.1.10.1";
    port = 443;
    scheme = "https";
  };
  homelabServices.proxmox = {
    title = "Proxmox";
    dashboard = "Network";
    host = "10.1.10.2";
    port = 8006;
    scheme = "https";
    insecure = true;
  };
  homelabServices.pikvm = {
    title = "PiKVM";
    dashboard = "Network";
    host = "10.1.10.150";
    port = 443;
    scheme = "https";
    insecure = true;
  };
  homelabServices.adguard-akeno = {
    title = "AdGuard Home (akeno)";
    icon = "adguard-home";
    dashboard = "Network";
    host = "akeno";
    port = 3000;
  };

  flake.nixosModules.${service} =
    { config, lib, ... }:
    let
      hl = config.homelab;

      address =
        host:
        {
          kurisu = "localhost";
          glados = hl.gladosIP;
          akeno = hl.akenoTS;
        }
        .${host} or host;

      mkVhost =
        name: s:
        lib.nameValuePair "${name}.${hl.domain}" {
          useACMEHost = hl.domain;
          extraConfig =
            "reverse_proxy ${s.scheme}://${address s.host}:${toString s.port}"
            + lib.optionalString s.insecure ''
               {
                transport http {
                  tls_insecure_skip_verify
                }
              }
            '';
        };
    in
    {
      sops.secrets = {
        elpsy-moe_api = {
          sopsFile = "${self}/secrets/homelab.yaml";
        };
        cloudflare_email = {
          sopsFile = "${self}/secrets/homelab.yaml";
        };
      };

      services = {
        ${service} = {
          enable = true;
          openFirewall = true;
          user = "${hl.acme.user}";
          group = "${hl.acme.group}";
          virtualHosts = lib.mapAttrs' mkVhost (lib.filterAttrs (_: s: s.host != null) services');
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
