{ ... }:
{
  flake.nixosModules.obs =
    { pkgs, ... }:
    {
      programs.obs-studio = {
        enable = true;
        enableVirtualCamera = true;
        plugins = with pkgs.obs-studio-plugins; [
          droidcam-obs
          obs-pipewire-audio-capture
          obs-vaapi
          obs-vkcapture
        ];
      };
    };
}
