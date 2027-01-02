{ inputs, ... }:
{
  flake.nixosModules.mangowm =
    { config, pkgs, ... }:
    {
      imports = [
        inputs.mangowm.nixosModules.mango
      ];

      programs.mango = {
        enable = true;
      };

      xdg.portal = {
        enable = true;
        wlr = {
          enable = true;
          settings = {
            screencast = {
              chooser_type = "dmenu";
              chooser_cmd = "/etc/profiles/per-user/${config.my.username}/bin/noctalia dmenu -p 'Select Screen'";
              max_fps = "60";
              force_mod_linear = true;
            };
          };
        };

        config = {
          mango = {
            default = [ "gtk" ];
            "org.freedesktop.impl.portal.Screenshot" = [ "wlr" ];
            "org.freedesktop.impl.portal.ScreenCast" = [ "wlr" ];
          };
        };

        extraPortals = [
          pkgs.xdg-desktop-portal-wlr
          pkgs.xdg-desktop-portal-gtk
        ];

        config = {
          common = {
            default = [
              "wlr"
              "gtk"
            ];
          };
        };
      };
    };

  flake.homeModules.mangowm =
    { ... }:
    {
      imports = [
        inputs.mangowm.hmModules.mango
      ];

      wayland.windowManager.mango = {
        enable = true;
        systemd.enable = true;
        autostart_sh = "";
        settings = {
          repeat_rate = 50;
          repeat_delay = 300;
          blur = 1;
          blur_optimized = 1;
          disable_trackpad = 1;
          drag_tile_to_tile = 1;
          enable_floating_snap = 1;
          exchange_cross_monitor = 1;
          focus_cross_monitor = 1;
          gap_inner_horizontal = 0;
          gap_inner_vertical = 0;
          gap_outer_horizontal = 0;
          gap_outer_vertical = 0;
          no_border_when_single = 1;
          focus_color = "0xb4befeff";
          border_color = "0x1e1e2eff";
          xkb_rules_layout = "gb";
          xkb_rules_options = "ctrl:nocaps";

          exec_once = [
            "dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP XDG_RUNTIME_DIR"
            "easyeffects &"
            "mullvad-vpn &"
            "noctalia &"
            "prismlauncher &"
            "steam &"
            "firefox &"
          ];

          device_rule = [
            "name:Endgame Gear Endgame Gear HS Dongle,accel_profile:1"
          ];

          monitor_rule = [
            "name:DP-1,width:3840,height:2160,refresh:160,x:0,y:1440"
            "name:DP-2,width:3440,height:1440,refresh:165,x:200,y:0"
            "name:HDMI-A-1,width:1600,height:1200,refresh:60,rr:1"
            "name:Virtual-1,width:1600,height:1200,refresh:60"
          ];

          blur_params = {
            radius = 5;
            num_passes = 2;
          };

          mousebind = [
            "SUPER,btn_left,moveresize,curmove"
            "SUPER,btn_right,moveresize,curresize"
          ];

          tag_rule = [
            "id:*,monitor_name:DP-1,layout_name:dwindle"
            "id:*,monitor_name:DP-2,layout_name:tile"
            "id:*,monitor_name:HDMI-A-1,layout_name:vertical_tile"
          ];

          window_rule = [
            "app_id:imv,is_floating:1"
            "app_id:org-prismlauncher-EntryPoint,is_floating:1"
            "app_id:qemu,is_floating:1"
            "app_id:gamescope,is_floating:1"
            "app_id:*[Ss]team_app.*,is_floating:1"
            "title:.*[Ll]unar.*,is_floating:1"
            "title:.*[Mm]inecraft.*,is_floating:1"
            "title:Choose Wallpaper,is_floating:1"
            "title:File Upload,is_floating:1"
            "title:Library,is_floating:1"
            "title:Open File,is_floating:1"
            "title:Save As,is_floating:1"
            "title:Select a File,is_floating:1"
            "title:mpv,is_floating:1"
            "title:waywall,is_floating:1"

            "app_id:firefox,tags:2"
            "app_id:steam,tags:3"
            "app_id:org.prismlauncher.PrismLauncher,tags:3"
            "app_id:equibop,tags:4"
            "app_id:mullvad-vpn,tags:9"
            "app_id:com.github.wwmm.easyeffects,tags:9"
          ];

          bind = [
            "NONE,XF86AudioMute,spawn,noctalia msg volume-mute"
            "NONE,XF86AudioRaiseVolume,spawn,noctalia msg volume-up"
            "NONE,XF86AudioLowerVolume,spawn,noctalia msg volume-down"
            "NONE,XF86MonBrightnessUp,spawn,noctalia msg brightness-up"
            "NONE,XF86MonBrightnessDown,spawn,noctalia msg brightness-down"

            "NONE,XF86AudioNext,spawn,noctalia msg media next"
            "NONE,XF86AudioPrev,spawn,noctalia msg media previous"
            "NONE,XF86AudioPlay,spawn,noctalia msg media toggle"

            "SUPER,1,view,1"
            "SUPER,2,view,2"
            "SUPER,3,view,3"
            "SUPER,4,view,4"
            "SUPER,5,view,5"
            "SUPER,6,view,6"
            "SUPER,7,view,7"
            "SUPER,8,view,8"
            "SUPER,9,view,9"

            "SUPER+SHIFT,1,tag,1"
            "SUPER+SHIFT,2,tag,2"
            "SUPER+SHIFT,3,tag,3"
            "SUPER+SHIFT,4,tag,4"
            "SUPER+SHIFT,5,tag,5"
            "SUPER+SHIFT,6,tag,6"
            "SUPER+SHIFT,7,tag,7"
            "SUPER+SHIFT,8,tag,8"
            "SUPER+SHIFT,9,tag,9"

            "SUPER,Q,killclient"
            "SUPER,F,togglefullscreen"
            "SUPER,S,toggleglobal"

            "SUPER,H,resizewin,-100,0"
            "SUPER,J,focusdir,left"
            "SUPER,K,focusdir,right"
            "SUPER,L,resizewin,+100,0"

            "SUPER+SHIFT,H,exchange_client,left"
            "SUPER+SHIFT,J,exchange_client,down"
            "SUPER+SHIFT,K,exchange_client,up"
            "SUPER+SHIFT,L,exchange_client,right"

            "SUPER+CTRL,J,focusdir,down"
            "SUPER+CTRL,k,focusdir,up"

            "SUPER+SHIFT,SPACE,togglefloating"
            "SUPER,BACKSPACE,spawn,noctalia msg session lock"

            "SUPER,W,spawn,firefox"
            "SUPER,E,spawn,noctalia msg panel-toggle launcher /emo"
            "SUPER+SHIFT,E,reload_config"
            "SUPER,R,spawn,foot -e yazi"
            "SUPER+SHIFT,R,spawn,thunar"
            "SUPER,Y,spawn,equibop"
            "SUPER,O,spawn,orca-slicer"
            "SUPER,A,spawn,noctalia msg bar-toggle"
            "SUPER,D,spawn,noctalia msg panel-toggle launcher"
            "SUPER,V,spawn,noctalia msg panel-toggle clipboard"
            "SUPER,B,spawn,foot -e btop"
            "SUPER,N,spawn,lights light.sonoff_zbdongle_e_light"
            "SUPER+SHIFT,M,spawn,spotify"
            "SUPER,Return,spawn,foot"

            "NONE,Print,spawn,screenshot area"
            "SUPER,Print,spawn,screenshot window"
            "SHIFT,Print,spawn,screenshot display"
            "NONE,Scroll_lock,spawn,screenshot display"
            "CTRL,Print,spawn,screenshot area-s"
            "CTRL+SUPER,Print,spawn,screenshot window-s"
            "CTRL+SHIFT,Print,spawn,screenshot display-s"
          ];
        };
      };
    };
}
