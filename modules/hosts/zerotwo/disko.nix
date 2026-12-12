{ inputs, ... }:
{
  den.aspects.zerotwo.nixos = {
    imports = [ inputs.disko.nixosModules.disko ];

    disko.devices.disk = {
      main = {
        device = "/dev/disk/by-id/nvme-Samsung_SSD_980_PRO_1TB_S5GXNX0W241122B";
        type = "disk";
        content = {
          type = "gpt";
          partitions = {
            ESP = {
              size = "1G";
              type = "EF00";
              content = {
                type = "filesystem";
                format = "vfat";
                mountpoint = "/boot";
                mountOptions = [ "umask=0077" ];
              };
            };
            swap = {
              size = "16G";
              content.type = "swap";
            };
            root = {
              size = "100%";
              content = {
                type = "filesystem";
                format = "ext4";
                mountpoint = "/";
              };
            };
          };
        };
      };

      hdd = {
        device = "/dev/disk/by-id/ata-HGST_HTS721010A9E630_JR10006P1V800F";
        type = "disk";
        content = {
          type = "gpt";
          partitions.data = {
            size = "100%";
            content = {
              type = "filesystem";
              format = "ext4";
              mountpoint = "/mnt/hdd";
              mountOptions = [ "nofail" ];
            };
          };
        };
      };
    };
  };
}
