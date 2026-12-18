{
  self,
  inputs,
  ...
}:
let
  hostname = baseNameOf ./.;
in
{
  flake.nixosConfigurations."${hostname}" = inputs.nixpkgs.lib.nixosSystem {
    system = "x86_64-linux";
    modules = with self.nixosModules; [
      base
      homeManager
      userConfig
      shell
      wifi
      (
        { config, ... }:
        {
          home-manager.users.${config.my.username}.imports = with self.homeModules; [
            shell
          ];
        }
      )
      "${inputs.nixpkgs}/nixos/modules/installer/cd-dvd/installation-cd-minimal.nix"
      (
        {
          config,
          pkgs,
          lib,
          ...
        }:
        {
          nixpkgs.config.allowUnfree = true;
          security.sudo.wheelNeedsPassword = false;
          boot.supportedFilesystems = [ "bcachefs" ];

          nix.settings.experimental-features = [
            "nix-command"
            "flakes"
          ];

          services = {
            getty.autologinUser = lib.mkForce config.my.username;
            openssh = {
              enable = true;
              settings.PermitRootLogin = "yes";
            };
          };

          environment.systemPackages = with pkgs; [
            fastfetch
            git
            gptfdisk
            neovim
            rsync
          ];

          users.users = {
            root = {
              initialPassword = "nixos";
              openssh.authorizedKeys.keys = [
                "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINWKYIrwL21t4Q/hbGUmLuVFOb1b77OHjbL0vqSo13kc ye@atlas"
              ];
            };
            ${config.my.username} = {
              isNormalUser = true;
              initialPassword = "nixos";
              extraGroups = [ "wheel" ];
              openssh.authorizedKeys.keys = [
                "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINWKYIrwL21t4Q/hbGUmLuVFOb1b77OHjbL0vqSo13kc ye@atlas"
              ];
            };
          };
          isoImage.squashfsCompression = "gzip -Xcompression-level 1";
        }
      )
    ];
  };
}
