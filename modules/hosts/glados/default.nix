{
  self,
  inputs,
  ...
}:
let
  hostname = baseNameOf ./.;
in
{
  flake.nixosConfigurations.${hostname} = self.lib.mkHost hostname (
    self.lib.profiles.server
    ++ [
      "flaresolverr"
      "forgejo"
      "immich"
      "jellyfin"
      "prowlarr"
      "qbittorrent"
      "radarr"
      "seerr"
      "share"
      "shareUser"
      "slskd"
      "sonarr"
      "syncthing"
    ]
  );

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
          enable32Bit = true;
          extraPackages = with pkgs; [
            intel-media-driver
            vpl-gpu-rt
            intel-compute-runtime
          ];
        };
      };

      environment.sessionVariables = {
        LIBVA_DRIVER_NAME = "iHD";
      };
    };
}
