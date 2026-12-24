{ ... }:
let
  service = "flaresolverr";
in
{
  homelabServices.flaresolverr = {
    title = "Flaresolverr";
    description = "Solves Cloudflare captchas";
    category = "Media";
    repo = "flaresolverr/flaresolverr";
  };

  flake.nixosModules.${service} =
    { ... }:
    {
      services = {
        ${service} = {
          enable = true;
          openFirewall = true;
        };
      };
    };
}
