{ self, inputs, ... }:
let
  hostname = baseNameOf ./.;
in
{
  flake.nixosConfigurations.${hostname} = self.lib.mkHost hostname [
    "discord"
    "preservation"
    "profileDesktop"
  ];

  flake.nixosModules."${hostname}Configuration" =
    { pkgs, ... }:
    {
      imports = [
        inputs.nixos-hardware.nixosModules.lenovo-thinkpad-t480
      ];

      networking = {
        hostName = "${hostname}";
        hostId = "544b7097";
      };

      hardware.graphics = {
        enable = true;
        extraPackages = with pkgs; [
          intel-media-driver
          intel-vaapi-driver
          libva-vdpau-driver
          libvdpau-va-gl
        ];
      };
    };
}
