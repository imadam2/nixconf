{ self, ... }:
let
  service = "website";
  port = 8088;
  root = "/srv/website";
  tunnel = "cc2ee781-28a0-4fe6-a54f-055e18864b02";
in
{
  homelabServices.${service} = {
    title = "imadam.xyz";
    url = "https://imadam.xyz";
    icon = "caddy";
    description = "My website";
    category = "Cloud";
    dashboard = "Cloud";
    host = "kurisu";
    inherit port;
  };

  flake.nixosModules.${service} =
    { config, pkgs, ... }:
    {
      services.caddy.virtualHosts.":${toString port}".extraConfig = ''
        bind 127.0.0.1
        root * ${root}
        encode zstd gzip
        file_server
      '';

      sops.secrets.website_tunnel.sopsFile = "${self}/secrets/homelab.yaml";

      services.cloudflared = {
        enable = true;
        tunnels.${tunnel} = {
          credentialsFile = config.sops.secrets.website_tunnel.path;
          ingress."imadam.xyz" = "http://127.0.0.1:${toString port}";
          default = "http_status:404";
        };
      };

      systemd.tmpfiles.rules = [ "d ${root} 0755 ${config.my.username} users -" ];
      environment.systemPackages = [ pkgs.rsync ];
    };
}
