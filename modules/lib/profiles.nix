{ ... }:
{
  flake.lib.profiles =
    let
      common = [
        "base"
        "git"
        "homeManager"
        "neovim"
        "shell"
        "stylix"
        "userConfig"
      ];
    in
    {
      desktop = common ++ [
        "audio"
        "desktop"
        "firefox"
        "mangowm"
        "media"
        "nfs"
        "noctalia"
        "packages"
        "screenshot"
        "services"
        "syncthing-client"
        "toggle-monitor-mode"
        "wifi"
      ];

      server = common ++ [
        "homelabConfig"
      ];
    };
}
