{
  self,
  ...
}:
let
  hostname = baseNameOf ./.;
in
{
  flake.nixosConfigurations.${hostname} = self.lib.mkHost hostname (
    self.lib.profiles.desktop
    ++ [
      "discord"
      "gaming"
      "obs"
      "osu"
      "nfsYui"
      "lights"
      "tailscale"
      "virtualization"
    ]
  );

  flake.nixosModules."${hostname}Configuration" =
    { pkgs, ... }:
    {
      topology.self = {
        name = "${hostname}";
        hardware.info = "Main Ryzen 5800x Desktop";
      };

      environment.systemPackages = with pkgs; [
        ffmpeg-full
        libva-utils
        mesa-demos
        immich-machine-learning
        v4l-utils
      ];

      powerManagement.cpuFreqGovernor = "performance";

      networking = {
        firewall = {
          allowedUDPPorts = [
            3003
          ];
          allowedTCPPorts = [
            3003
          ];
        };
      };

      boot = {
        binfmt.emulatedSystems = [ "aarch64-linux" ];
        kernelModules = [
          "v4l2loopback"
        ];
        extraModulePackages = [
          pkgs.linuxPackages_latest.v4l2loopback
        ];
        kernelParams = [
          "amd_iommu=on"
          "iommu=pt"
          "mitigations=off"
          "amd_pstate=active"
        ];
      };

      services = {
        hardware.openrgb = {
          enable = true;
          package = pkgs.openrgb-with-all-plugins;
          motherboard = "amd";
          server.port = 6742;
        };
      };

      systemd.user.services.openrgb-blue-profile = {
        description = "Apply Blue OpenRGB Direct Mode to Motherboard Devices";
        wantedBy = [ "mango-session.target" ];
        after = [ "mango-session.target" ];
        serviceConfig = {
          Type = "oneshot";
          ExecStart = "${pkgs.openrgb}/bin/openrgb --device \"ASUS ROG STRIX B450-F GAMING II\" --mode Direct --color 1D79D0 --device \"ASUS ROG STRIX B450-F GAMING II Addressable\" --mode Direct --color 1D79D0";
        };
      };

      hardware = {
        cpu.amd.updateMicrocode = true;
        amdgpu.overdrive.enable = true;
        graphics = {
          enable = true;
          enable32Bit = true;
          extraPackages = with pkgs; [
            libva
            libva-vdpau-driver
            libvdpau-va-gl
            rocmPackages.clr.icd
          ];
          extraPackages32 = with pkgs.pkgsi686Linux; [
            libva
          ];
        };
      };
    };
}
