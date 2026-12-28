{
  self,
  lib,
  config,
  ...
}:
let
  inherit (lib) mkOption types;
  optional =
    type:
    mkOption {
      type = types.nullOr type;
      default = null;
    };
in
{
  options.homelabServices = mkOption {
    default = { };
    type = types.attrsOf (
      types.submodule (
        { name, ... }:
        {
          options = {
            title = optional types.str;
            description = optional types.str;
            category = mkOption {
              type = types.str;
              default = "Services";
            };
            icon = mkOption {
              type = types.str;
              default = name;
            };
            dashboard = optional types.str;
            repo = optional types.str;
            url = optional types.str;

            host = optional types.str;
            port = optional types.port;
            scheme = mkOption {
              type = types.enum [
                "http"
                "https"
              ];
              default = "http";
            };
            insecure = mkOption {
              type = types.bool;
              default = false;
            };
          };
        }
      )
    );
  };

  config.flake.lib.readme =
    let
      row =
        s:
        "| <img src='https://cdn.jsdelivr.net/gh/selfhst/icons@main/svg/${s.icon}.svg' width=32 height=32> "
        + "| ${s.title} | ${s.description} | ${s.category} |\n";
      section =
        host: system:
        let
          found = lib.filter (f: config.homelabServices ? ${f}) (system.features or [ ]);
        in
        lib.optionalString (found != [ ]) (
          "\n### ${host}\n\n| Icon | Name | Description | Category |\n| --- | --- | --- | --- |\n"
          + lib.concatMapStrings (f: row config.homelabServices.${f}) found
        );
    in
    "\n## homelab\n" + lib.concatStrings (lib.mapAttrsToList section self.nixosConfigurations);
}
