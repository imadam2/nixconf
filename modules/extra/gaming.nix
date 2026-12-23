{ ... }:
{
  flake.nixosModules.gaming =
    { config, pkgs, ... }:
    {
      hardware.steam-hardware.enable = true;

      users.users.${config.my.username}.extraGroups = [ "gamemode" ];

      services = {
        sunshine = {
          enable = true;
          openFirewall = true;
        };
      };

      programs = {
        gamemode.enable = true;
        steam = {
          enable = true;
          gamescopeSession.enable = true;
          localNetworkGameTransfers.openFirewall = true;
          package = pkgs.steam.override {
            extraEnv = {
              MANGOHUD = true;
              OBS_VKCAPTURE = true;
            };
          };
        };
      };

      environment.systemPackages = with pkgs; [
        faugus-launcher
        gamemode
        libnotify
        protontricks
        protonup-qt
        steamtinkerlaunch
        waywall
        wineWow64Packages.staging
        winetricks
        wlr-randr
        zulu
      ];
    };

  flake.homeModules.gaming =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        mangohud
        (prismlauncher.override {
          textToSpeechSupport = false;
          additionalLibs = [
            libxt
            libxtst
            libxkbcommon
            libxinerama
          ];
          jdks = [
            graalvmPackages.graalvm-ce
            zulu
            zulu17
          ];
        })
      ];
    };
}
