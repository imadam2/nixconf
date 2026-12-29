{ ... }:
let
  hostname = baseNameOf ./.;
in
{
  flake.nixosModules."${hostname}Hardware" =
    {
      config,
      lib,
      modulesPath,
      ...
    }:
    {
      imports = [
        (modulesPath + "/installer/scan/not-detected.nix")
      ];

      boot = {
        kernelModules = [ "kvm-intel" ];
        extraModulePackages = [ ];
        initrd = {
          kernelModules = [ ];
          availableKernelModules = [
            "uhci_hcd"
            "ehci_pci"
            "ata_piix"
            "ahci"
            "firewire_ohci"
            "usb_storage"
            "sd_mod"
            "sdhci_pci"
          ];
        };
      };

      swapDevices = [ ];

      nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
      hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
    };
}
