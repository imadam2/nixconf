{ ... }:
{
  flake.nixosModules.osu =
    { ... }:
    {
      hardware.opentabletdriver = {
        enable = true;
        daemon.enable = true;
      };

      services.udev.extraRules = ''
        KERNEL=="hidraw*", ATTRS{idVendor}=="056a", MODE="0660", GROUP="users"
        SUBSYSTEM=="usb", ATTR{idVendor}=="0ac3", MODE="0660", GROUP="users"
      '';
    };

  flake.homeModules.osu =
    { pkgs, ... }:
    {
      xdg.mimeApps = {
        enable = true;
        defaultApplications = {
          "application/x-osu-skin-archive" = "osu!.desktop";
          "application/x-osu-beatmap-archive" = "osu!.desktop";
        };
      };

      home.packages = with pkgs; [
        osu-lazer-bin
      ];
    };
}
