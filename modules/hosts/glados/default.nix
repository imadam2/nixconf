{
  self,
  inputs,
  ...
}:
let
  hostname = baseNameOf ./.;
in
{
  flake.nixosConfigurations."${hostname}" = inputs.nixpkgs.lib.nixosSystem {
    modules = with self.nixosModules; [
      self.nixosModules."${hostname}Configuration"
      self.nixosModules."${hostname}Hardware"
      self.nixosModules."${hostname}Disko"
      self.nixosModules."${hostname}Drives"

      flaresolverr
      immich
      jellyfin
      profileServer
      prowlarr
      qbittorrent
      radarr
      seerr
      share
      shareUser
      slskd
      sonarr
      syncthing
      (
        { config, ... }:
        {
          home-manager.users.${config.my.username}.imports = with self.homeModules; [
            profileServer
          ];
        }
      )
    ];
  };

  flake.nixosModules."${hostname}Configuration" =
    {
      pkgs,
      lib,
      ...
    }:
    {
      topology.self = {
        name = "${hostname}";
        hardware.info = "3U Main media and storage server";
      };

      networking = {
        hostName = "${hostname}";
        firewall = {
          allowedTCPPorts = [
            27973
          ];
          allowedUDPPorts = [
            27973
          ];
        };
      };

      systemd.services.agent = {
        description = "Glance Agent";
        after = [ "network.target" ];
        wantedBy = [ "multi-user.target" ];

        serviceConfig = {
          ExecStart = lib.getExe pkgs.glance-agent;
          Restart = "on-failure";
          DynamicUser = true;
        };
      };

      environment.systemPackages = with pkgs; [
        hddtemp
        hdparm
        intel-gpu-tools
        powertop
        smartmontools
      ];

      powerManagement = {
        enable = true;
        cpuFreqGovernor = "schedutil";
      };

      hardware = {
        enableRedistributableFirmware = true;
        cpu.intel.updateMicrocode = true;
        enableAllFirmware = true;
        graphics = {
          enable = true;
          extraPackages = with pkgs; [
            intel-media-driver
            vpl-gpu-rt
            intel-compute-runtime
          ];
          enable32Bit = true;
        };
      };

      environment.sessionVariables = {
        LIBVA_DRIVER_NAME = "iHD";
      };
    };
}
