{ inputs, self, ... }:
{
  flake.nixosModules.base =
    {
      config,
      pkgs,
      lib,
      ...
    }:
    {
      imports = [
        inputs.disko.nixosModules.disko
        inputs.nix-index-database.nixosModules.default
        inputs.nix-topology.nixosModules.default
        inputs.sops-nix.nixosModules.sops
      ];

      system.stateVersion = config.my.stateVersion;
      nixpkgs.config.allowUnfree = true;

      time.timeZone = config.my.timezone;
      i18n.defaultLocale = config.my.locale;

      security.sudo.wheelNeedsPassword = false;

      programs = {
        nix-index-database.comma.enable = true;
        fish.enable = true;
        ssh.extraConfig = ''
          Host akeno
            HostName akeno.tailbcaf4e.ts.net
          Host mayurinixos
            HostName 192.168.122.44
        '';
      };

      zramSwap = {
        enable = true;
        algorithm = "zstd";
        memoryPercent = 200;
      };

      users.users = {
        root.hashedPasswordFile = config.sops.secrets.password.path;
        ${config.my.username} = {
          isNormalUser = true;
          home = config.my.homeDir;
          shell = pkgs.fish;
          hashedPasswordFile = config.sops.secrets.password.path;
          openssh.authorizedKeys.keys = config.my.sshKeys;
          extraGroups = [
            "wheel"
            "networkmanager"
            "input"
            "plugdev"
          ];
        };
      };

      nix = {
        gc = {
          automatic = true;
          dates = "weekly";
          options = "--delete-older-than 14d";
        };
        settings = {
          use-xdg-base-directories = true;
          auto-optimise-store = true;
          trusted-users = [
            "@wheel"
          ];
          experimental-features = [
            "nix-command"
            "flakes"
          ];
          substituters = [
            "https://cache.nixos.org"
            "https://nix-community.cachix.org"
            "https://noctalia.cachix.org"
          ];
          trusted-public-keys = [
            "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
            "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
            "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
          ];
          extra-substituters = [
            "https://noctalia.cachix.org"
          ];
          extra-trusted-public-keys = [
            "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
          ];
        };
      };

      sops = {
        defaultSopsFile = "${self}/secrets/secrets.yaml";
        age.sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];
        secrets = {
          password = {
            neededForUsers = true;
          };
          password_plaintext = {
          };
        };
      };

      boot = {
        kernelPackages = pkgs.linuxPackages_latest;
        loader = {
          efi.canTouchEfiVariables = lib.mkDefault true;
          systemd-boot = {
            enable = lib.mkDefault true;
            configurationLimit = 5;
          };
        };
      };

      services = {
        fstrim.enable = true;
        openssh = {
          enable = true;
          settings.PasswordAuthentication = false;
        };
        resolved = {
          enable = true;
          settings.Resolve = {
            domains = [
              "${config.my.domain}"
              "~${config.my.domain}"
            ];
          };
        };
      };

      networking = {
        domain = "${config.my.domain}";
        networkmanager = {
          enable = true;
          dns = "systemd-resolved";
        };
      };

      environment = {
        systemPackages = with pkgs; [
          bc
          curl
          dix
          dust
          dysk
          gdu
          just
          killall
          neovim
          nh
          p7zip
          sops
          unrar
          unzip
          wget
        ];
        sessionVariables = {
          ANDROID_USER_HOME = "$HOME/.local/share/android";
          CARGO_HOME = "$HOME/.local/share/cargo";
          GNUPGHOME = "$HOME/.local/share/gnupg";
          HISTFILE = "$HOME/.local/state/bash_history";
          MOZ_LEGACY_PROFILES = "0";
          NODE_REPL_HISTORY = "$HOME/.local/state/node_history";
          NSS_DEFAULT_DB_DIR = "$HOME/.local/share/pki/nssdb";
          WGETRC = "$HOME/.config/wget/wgetrc";
          WINEPREFIX = "$HOME/.local/share/wine";
          XCOMPOSECACHE = "$HOME/.cache/xcompose";
          _JAVA_OPTIONS = "-Djava.util.prefs.userRoot=$HOME/.config/java";
        };
      };
    };
}
