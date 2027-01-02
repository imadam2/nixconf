{ ... }:
let
  service = "flaresolverr";
in
{
  homelabServices.${service} = {
    title = "Flaresolverr";
    description = "Solves Cloudflare captchas";
    category = "Media";
    repo = "${service}/${service}";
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
