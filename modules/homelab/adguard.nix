{ ... }:
let
  service = "adguardhome";
  port = 3000;
  routerDns = "10.1.10.1:5335";
in
{
  homelabServices.${service} = {
    title = "AdGuard Home";
    description = "DNS Adblocker";
    icon = "adguard-home";
    dashboard = "Network";
    repo = "${service}team/${service}";
    host = "kurisu";
    inherit port;
  };

  flake.nixosModules.${service} =
    { config, lib, ... }:
    let
      hl = config.homelab;

      filter = id: list: {
        inherit id;
        enabled = true;
        name = list.name;
        url = list.url;
      };

      registry =
        number: "https://adguardteam.github.io/HostlistsRegistry/assets/filter_${toString number}.txt";
    in
    {
      networking.firewall = {
        allowedTCPPorts = [ 53 ];
        allowedUDPPorts = [ 53 ];
      };

      services = {
        resolved.settings.Resolve = lib.mkForce {
          DNSStubListener = false;
        };

        ${service} = {
          enable = true;
          openFirewall = true;
          inherit port;
          settings = {
            http.address = "0.0.0.0:${toString port}";

            filtering = {
              rewrites_enabled = true;
              rewrites = [
                {
                  domain = "kurisu.${config.my.domain}";
                  answer = "10.1.10.54";
                  enabled = true;
                }
              ];
            };

            dns = {
              bind_hosts = [ "0.0.0.0" ];
              port = 53;
              upstream_mode = "parallel";
              local_domain_name = hl.domain;
              cache_size = 4194304;
              cache_enabled = true;
              cache_ttl_min = 300;
              cache_ttl_max = 72000;
              cache_optimistic = true;
              enable_dnssec = false;
              ratelimit = 0;

              upstream_dns = [
                "[/${hl.domain}/]${routerDns}"
                "quic://dns.nextdns.io"
                "tls://dns.quad9.net"
                "https://cloudflare-dns.com/dns-query"
                "tls://unfiltered.adguard-dns.com"
              ];
              bootstrap_dns = [
                "9.9.9.9"
                "149.112.112.112"
                "1.1.1.1"
                "1.0.0.1"
                "8.8.8.8"
                "8.8.4.4"
              ];
              private_reverse_dns_upstream = [ routerDns ];
            };

            filters = lib.imap1 filter [
              {
                name = "AdGuard DNS filter";
                url = "https://adguardteam.github.io/AdGuardSDNSFilter/Filters/filter.txt";
              }
              {
                name = "AdAway Default Blocklist";
                url = registry 2;
              }
              {
                name = "1Hosts (Pro)";
                url = registry 64;
              }
              {
                name = "AdGuard DNS Popup Hosts filter";
                url = registry 59;
              }
              {
                name = "AWAvenue ads rule";
                url = registry 53;
              }
              {
                name = "Dan Pollock's List";
                url = registry 4;
              }
              {
                name = "HaGeZi's Pro++ Blocklist";
                url = registry 51;
              }
              {
                name = "Steven Black's list";
                url = registry 33;
              }
              {
                name = "OISD Blocklist Big";
                url = registry 27;
              }
              {
                name = "Peter Lowe's Blocklist";
                url = registry 3;
              }
            ];
          };
        };
      };
    };
}
