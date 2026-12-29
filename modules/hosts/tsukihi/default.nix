{ self, inputs, ... }:
let
  hostname = baseNameOf ./.;
in
{
  flake.nixosConfigurations.${hostname} = self.lib.mkHost hostname [
    "profileDesktop"
    "wifi"
  ];

  flake.nixosModules."${hostname}Configuration" =
    { lib, ... }:
    {
      imports = [
        inputs.nixos-hardware.nixosModules.lenovo-thinkpad
      ];

      networking = {
        hostName = "${hostname}";
        hostId = "d87b1698";
      };

      boot.loader = {
        systemd-boot.enable = lib.mkForce false;
        efi.canTouchEfiVariables = lib.mkForce false;

        grub = {
          enable = lib.mkForce true;
          device = lib.mkForce "/dev/sda";
          useOSProber = lib.mkForce true;
        };
      };
    };
}
