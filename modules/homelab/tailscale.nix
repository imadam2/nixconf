{ self, ... }:
let
  service = "tailscale";
in
{
  flake.nixosModules.${service} =
    { config, ... }:
    {
      sops.secrets = {
        "${service}_key" = {
          sopsFile = "${self}/secrets/homelab.yaml";
        };
      };

      services = {
        ${service} = {
          enable = true;
          authKeyFile = config.sops.secrets.tailscale_key.path;
          openFirewall = true;
          extraSetFlags = [ "--ssh" ];
        };
      };
    };
}
