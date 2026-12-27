{ self, ... }:
{
  flake.nixosModules.tailscale =
    { config, ... }:
    {
      sops.secrets = {
        tailscale_key = {
          sopsFile = "${self}/secrets/homelab.yaml";
        };
      };

      services = {
        tailscale = {
          enable = true;
          authKeyFile = config.sops.secrets.tailscale_key.path;
          openFirewall = true;
          extraSetFlags = [ "--ssh" ];
        };
      };
    };
}
