{ ... }:
{
  flake.nixosModules.nfsYui =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [ nfs-utils ];
      services.rpcbind.enable = true;

      boot = {
        supportedFilesystems = [
          "nfs"
          "nfs4"
        ];
        kernelModules = [
          "nfs"
          "nfs4"
        ];
      };

      fileSystems."/media/ISOS" = {
        device = "yui:/";
        fsType = "nfs4";
        options = [
          "nfsvers=4.2"
          "noatime"
          "rsize=65536"
          "wsize=65536"
        ];
      };

      systemd.automounts = [
        {
          where = "/media/ISOS";
          wantedBy = [ "multi-user.target" ];
          automountConfig = {
            TimeoutIdleSec = "300";
            DirectoryMode = "0755";
          };
        }
      ];
    };
}
