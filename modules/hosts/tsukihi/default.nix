{ self, inputs, ... }:
let
  hostname = baseNameOf ./.;
in
{
  flake.nixosConfigurations.${hostname} = self.lib.mkHost hostname (
    self.lib.profiles.desktop
    ++ [
      "wifi"
    ]
  );

  flake.nixosModules."${hostname}Configuration" =
    { lib, ... }:
    {
      imports = [
        inputs.nixos-hardware.nixosModules.lenovo-thinkpad
      ];

      networking = {
        hostId = "d87b1698";
      };

      boot.loader = {
        systemd-boot.enable = lib.mkForce false;
        efi.canTouchEfiVariables = lib.mkForce false;

        grub = {
          enable = lib.mkForce true;
          device = lib.mkForce "/dev/sda";
          useOSProber = lib.mkForce true;
          extraEntries = ''
            menuentry "Windows XP" {
              insmod part_msdos
              insmod ntldr
              set root=(hd0,msdos1)
              ntldr /xpldr
              boot
            }
          '';
        };
      };
    };
}
