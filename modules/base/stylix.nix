{ self, inputs, ... }:
{
  flake.nixosModules.stylix =
    { pkgs, ... }:
    {
      imports = [
        inputs.stylix.nixosModules.stylix
      ];

      home-manager.sharedModules = [
        (
          { ... }:
          {
            stylix.targets.xresources.enable = false;
          }
        )
      ];

      stylix = {
        enable = true;
        base16Scheme = "${pkgs.base16-schemes}/share/themes/catppuccin-mocha.yaml";
        polarity = "dark";
        opacity.terminal = 1.0;
        image = "${self}/assets/wall.png";
        fonts = {
          monospace = {
            package = pkgs.nerd-fonts.caskaydia-mono;
            name = "Caskaydia Mono Nerd Font Mono";
          };

          serif = {
            package = pkgs.noto-fonts;
            name = "Noto Serif";
          };

          sansSerif = {
            package = pkgs.noto-fonts;
            name = "Noto Sans";
          };

          emoji = {
            package = pkgs.noto-fonts-color-emoji;
            name = "Noto Color Emoji";
          };
        };
      };
    };
}
