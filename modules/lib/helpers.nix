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

    mkNfsMount = path: server: {
      fileSystems.${path} = {
        device = "${server}:/";
        fsType = "nfs4";
        options = [
          "nfsvers=4.2"
          "noatime"
          "rsize=65536"
          "wsize=65536"
          "noauto"
          "_netdev"
          "x-systemd.automount"
          "x-systemd.idle-timeout=300"
        ];
      };
    };

    bothPorts = ports: {
      allowedTCPPorts = ports;
      allowedUDPPorts = ports;
    };
  };
}
