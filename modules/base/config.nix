{ ... }:
{
  flake.nixosModules.userConfig =
    { config, lib, ... }:
    {
      options.my = with lib; {
        domain = mkOption { type = types.str; };
        gitEmail = mkOption { type = types.str; };
        gitName = mkOption { type = types.str; };
        locale = mkOption { type = types.str; };
        sshKeys = mkOption { type = types.listOf types.str; };
        stateVersion = mkOption { type = types.str; };
        timezone = mkOption { type = types.str; };
        username = mkOption { type = types.str; };
        homeDir = mkOption {
          type = types.str;
          default = "/home/${config.my.username}";
        };
      };

      config.my = {
        domain = "elpsy.moe";
        gitEmail = "248238336+imadam2@users.noreply.github.com";
        gitName = "imadam2";
        locale = "en_GB.UTF-8";
        stateVersion = "26.11";
        timezone = "Europe/Belfast";
        username = "ye";
        sshKeys = [
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINWKYIrwL21t4Q/hbGUmLuVFOb1b77OHjbL0vqSo13kc ye@atlas"
        ];
      };
    };
}
