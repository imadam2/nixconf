{ self, inputs, ... }:
{
  flake.homeModules.noctalia =
    {
      osConfig,
      pkgs,
      lib,
      ...
    }:
    let
      wallpaperDir = "/media/NAS/storage/Pictures/Wallpapers";
    in
    {
      imports = [
        inputs.noctalia.homeModules.default
      ];

      programs.noctalia = {
        enable = true;
        settings = {
          theme = {
            builtin = "stylix";
          };
          shell = {
            avatar_path = "${self}/assets/pfp.png";
            corner_radius_scale = 0;
            font_family = lib.mkForce "Caskaydia Mono Nerd Font Mono";
            screen_time_enabled = true;
            launcher = {
              providers.windows.global = false;
              categories = false;
              compact = true;
              sort_by_usage = false;
            };
          };
          widget = {
            active_window = {
              max_length = 350;
            };
            battery = {
              display_mode = "glyph";
            };
            clock = {
              format = "{:%a %d %b} {:%H:%M:%S}";
            };
            media = {
              max_length = 800;
            };
            spacer_2 = {
              length = 3;
              type = "spacer";
            };
            workspaces = {
              active_pill_size = 1;
              anchor = true;
              capsule_padding = 10;
              empty_color = "primary";
              focused_color = "primary";
              font_scale = 1;
              hide_when_empty = true;
              labels_only_when_occupied = true;
              max_label_chars = 1;
              occupied_color = "on_primary";
              scale = 1.5;
              style = "regular";
            };
          };
          wallpaper = {
            directory = "${wallpaperDir}";
            default = {
            };
          };
          bar = {
            bar = {
              border = "on_primary";
              border_width = 20.0;
              capsule = true;
              capsule_fill = "on_primary";
              capsule_radius = 0;
              capsule_thickness = 1;
              concave_edge_corners = false;
              font_weight = 700;
              margin_edge = 0;
              margin_ends = 0;
              padding = 0;
              panel_overlap = 0;
              position = "top";
              radius = 0;
              shadow = false;
              thickness = 25;
              widget_spacing = 0;
              start = [
                "workspaces"
                "spacer_2"
                "active_window"
                "spacer_2"
                "media"
              ];
              center = [
              ];
              end = [
                "audio_visualizer"
                "spacer_2"
                "temp"
                "cpu"
                "ram"
                "bluetooth"
                "spacer_2"
                "brightness"
                "volume"
                "spacer_2"
                "tray"
                "spacer_2"
                "clock"
                "spacer_2"
                "control-center"
              ];
            };
          };
        };
      };
    };
}
