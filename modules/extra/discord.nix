{ ... }:
{
  flake.homeModules.discord =
    { ... }:
    {
      programs.vesktop = {
        enable = true;
        settings = {
          arRPC = true;
          discordBranch = "canary";
          hardwareAcceleration = true;
          hardwareVideoAcceleration = false;
          hardwareVideoEncoding = false;
          nativeTitleBar = false;
          staticTitle = false;
          enableMenu = false;
          enableShadow = true;
          enableRoundedCorners = true;
          enableSplashScreen = true;
          splashTheming = true;
          tray = true;
          minimizeToTray = true;
          clickTrayToShowHide = false;
          disableMinSize = false;
          disableSmoothScroll = false;
          enableTaskbarFlashing = false;
          openLinksWithElectron = false;
          autoStartMinimized = false;
          splashPixelated = false;
          webRTCIPHandlingPolicy = "default";
          appBadge = true;
          transparencyOption = "none";
        };
      };
    };
}
