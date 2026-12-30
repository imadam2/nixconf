{
  self,
  inputs,
  lib,
  ...
}:
{
  options.flake.lib = lib.mkOption {
    type = lib.types.lazyAttrsOf lib.types.raw;
    default = { };
  };

  config.flake.lib = {
    withFeatures =
      names:
      { config, ... }:
      let
        pick = set: map (n: set.${n}) (lib.filter (n: set ? ${n}) names);
        unknown = lib.filter (n: !(self.nixosModules ? ${n} || self.homeModules ? ${n})) names;
      in
      {
        imports = lib.throwIf (unknown != [ ]) "Unknown features: ${toString unknown}" (
          pick self.nixosModules
        );
        home-manager.users.${config.my.username}.imports = pick self.homeModules;
      };

    mkHost =
      name: features:
      inputs.nixpkgs.lib.nixosSystem {
        modules =
          map (s: self.nixosModules."${name}${s}") (
            lib.filter (s: self.nixosModules ? "${name}${s}") [
              "Configuration"
              "Hardware"
              "Disko"
              "Drives"
            ]
          )
          ++ [
            { networking.hostName = name; }
            (self.lib.withFeatures features)
          ];
      }
      // {
        inherit features;
      };

    resolution = monitors: {
      home-manager.sharedModules = [
        {
          wayland.windowManager.mango.settings = {
            monitor_rule = lib.mapAttrsToList (
              name: m:
              "name:${name},width:${toString m.width},height:${toString m.height}"
              + ",refresh:${toString (m.refresh or 60)}"
              + lib.optionalString (m ? x || m ? y) ",x:${toString (m.x or 0)},y:${toString (m.y or 0)}"
              + lib.optionalString (m ? rotate) ",rr:${toString m.rotate}"
            ) monitors;

            tag_rule = lib.mapAttrsToList (name: m: "id:*,monitor_name:${name},layout_name:${m.layout}") (
              lib.filterAttrs (_: m: m ? layout) monitors
            );
          };
        }
      ];
    };
  };
}
