{ ... }:
{
  flake.homeModules.discord =
    { ... }:
    {
      programs.vesktop = {
        enable = true;
        settings = {
          appBadge = true;
          arRPC = true;
          autoStartMinimized = false;
          clickTrayToShowHide = false;
          disableMinSize = false;
          disableSmoothScroll = false;
          discordBranch = "canary";
          enableMenu = false;
          enableRoundedCorners = true;
          enableShadow = true;
          enableSplashScreen = true;
          enableTaskbarFlashing = false;
          hardwareAcceleration = true;
          hardwareVideoAcceleration = false;
          hardwareVideoEncoding = false;
          minimizeToTray = true;
          nativeTitleBar = false;
          openLinksWithElectron = false;
          splashPixelated = false;
          splashTheming = true;
          staticTitle = false;
          transparencyOption = "none";
          tray = true;
          webRTCIPHandlingPolicy = "default";
          splashColor = "rgb(243, 243, 244)";
          splashBackground = "rgb(30, 30, 46)";
          spellCheckLanguages = [
            "en-GB"
            "en"
          ];
        };
      };
    };
}
