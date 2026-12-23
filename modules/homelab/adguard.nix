{ ... }:
let
  service = "adguardhome";
  serviceAlt = "adguard-home";
  port = 3000;
in
{
  flake.nixosModules.${service} =
    { config, lib, ... }:
    let
      hl = config.homelab;
    in
    {
      networking.firewall = {
        allowedTCPPorts = [
          53
        ];
        allowedUDPPorts = [
          53
        ];
      };

      services = {
        resolved.settings.Resolve = lib.mkForce {
          DNSStubListener = false;
        };
        ${service} = {
          enable = true;
          openFirewall = true;
          settings = {
            http = {
              address = "0.0.0.0:${toString port}";
            };
            filtering = {
              rewrites_enabled = true;
              rewrites = [
                {
                  domain = "glados.${config.my.domain}";
                  answer = "10.1.10.3";
                  enabled = true;
                }
                {
                  domain = "mayuri.${config.my.domain}";
                  answer = "10.1.10.22";
                  enabled = true;
                }
                {
                  domain = "illyasviel.${config.my.domain}";
                  answer = "10.1.10.36";
                  enabled = true;
                }
                {
                  domain = "kurisu.${config.my.domain}";
                  answer = "10.1.10.54";
                  enabled = true;
                }
                {
                  domain = "pikvm.${config.my.domain}";
                  answer = "10.1.10.150";
                  enabled = true;
                }
                {
                  domain = "misato.${config.my.domain}";
                  answer = "10.1.10.190";
                  enabled = true;
                }
                {
                  domain = "ritsuko.${config.my.domain}";
                  answer = "10.1.10.209";
                  enabled = true;
                }
                {
                  domain = "wled-bedroom.${config.my.domain}";
                  answer = "10.1.20.244";
                  enabled = true;
                }
                {
                  domain = "mayuriNixOS.${config.my.domain}";
                  answer = "10.1.20.101";
                  enabled = true;
                }
              ];
            };
            dns = {
              bind_hosts = [ "0.0.0.0" ];
              port = 53;
              upstream_mode = "parallel";
              local_domain_name = "${hl.domain}";
              cache_size = 4194304;
              cache_enabled = true;
              cache_ttl_min = 300;
              cache_ttl_max = 72000;
              cache_optimistic = true;
              enable_dnssec = false;
              ratelimit = 0;
              upstream_dns = [
                "quic://dns.nextdns.io"
                "tls://dns.quad9.net"
                "https://cloudflare-dns.com/dns-query"
                "tls://unfiltered.adguard-dns.com"
              ];
              bootstrap_dns = [
                "9.9.9.9"
                "1.1.1.1"
                "1.0.0.1"
                "2606:4700:4700::1111"
                "2606:4700:4700::1001"
                "8.8.8.8"
                "8.8.4.4"
                "2001:4860:4860::8888"
                "2001:4860:4860::8844"
                "9.9.9.9"
                "149.112.112.112"
                "2620:fe::fe"
                "2620:fe::9"
                "127.0.0.1:5335"
              ];
              private_reverse_dns_upstream = [
                "127.0.0.1:5335"
              ];
            };

            filters = [
              {
                enabled = true;
                url = "https://adguardteam.github.io/AdGuardSDNSFilter/Filters/filter.txt";
                name = "AdGuard DNS filter";
                id = 1;
              }
              {
                enabled = true;
                url = "https://adguardteam.github.io/HostlistsRegistry/assets/filter_2.txt";
                name = "AdAway Default Blocklist";
                id = 2;
              }
              {
                enabled = true;
                url = "https://adguardteam.github.io/HostlistsRegistry/assets/filter_64.txt";
                name = "1Hosts (Pro)";
                id = 3;
              }
              {
                enabled = true;
                url = "https://adguardteam.github.io/HostlistsRegistry/assets/filter_59.txt";
                name = "AdGuard DNS Popup Hosts filter";
                id = 4;
              }
              {
                enabled = true;
                url = "https://adguardteam.github.io/HostlistsRegistry/assets/filter_53.txt";
                name = "AWAvenue ads rule";
                id = 5;
              }
              {
                enabled = true;
                url = "https://adguardteam.github.io/HostlistsRegistry/assets/filter_4.txt";
                name = "Dan Pollock's List";
                id = 6;
              }
              {
                enabled = true;
                url = "https://adguardteam.github.io/HostlistsRegistry/assets/filter_51.txt";
                name = "HaGeZi's Pro++ Blocklist";
                id = 7;
              }
              {
                enabled = true;
                url = "https://adguardteam.github.io/HostlistsRegistry/assets/filter_33.txt";
                name = "Steven Black's list";
                id = 8;
              }
              {
                enabled = true;
                url = "https://adguardteam.github.io/HostlistsRegistry/assets/filter_27.txt";
                name = "OISD Blocklist Big";
                id = 9;
              }
              {
                enabled = true;
                url = "https://adguardteam.github.io/HostlistsRegistry/assets/filter_3.txt";
                name = "Peter Lowe's Blocklist";
                id = 10;
              }
            ];
          };
        };
      };

      services.caddy.virtualHosts = {
        "${service}.${hl.domain}" = {
          useACMEHost = "${hl.domain}";
          extraConfig = ''
            reverse_proxy "localhost:${toString port}"
          '';
        };
      };
    };
}
