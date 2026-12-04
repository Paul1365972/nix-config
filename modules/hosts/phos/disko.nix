{ inputs, lib, ... }:
{
  den.aspects.phos.nixos =
    { config, ... }:
    {
      imports = [ inputs.disko.nixosModules.disko ];

      # Windows owns the partition table and the boot partition; disko is handed one partition, never the disk.
      disko.devices.disk.nixos = {
        device = "/dev/disk/by-partlabel/nixos";
        type = "disk";
        content = {
          type = "btrfs";
          subvolumes = {
            "/root" = {
              mountpoint = "/";
              mountOptions = [
                "compress=zstd"
                "noatime"
              ];
            };
            "/home" = {
              mountpoint = "/home";
              mountOptions = [
                "compress=zstd"
                "noatime"
              ];
            };
            "/nix" = {
              mountpoint = "/nix";
              mountOptions = [
                "compress=zstd"
                "noatime"
              ];
            };
            "/swap" = {
              mountpoint = "/.swapvol";
              swap.swapfile.size = "16G";
            };
          };
        };
      };

      fileSystems."/boot" = lib.mkIf config.disko.enableConfig {
        device = "/dev/disk/by-partuuid/ec2d320b-d13e-41ae-8d6e-ebea5dc80039";
        fsType = "vfat";
        options = [ "umask=0077" ];
      };
    };
}
