{ inputs, ... }:
let
  mountOptions = [
    "compress=zstd"
    "noatime"
  ];
in
{
  flake-file.inputs = {
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    lanzaboote.url = "github:nix-community/lanzaboote/v1.2.0";
  };

  den.aspects.phos.nixos =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      imports = [
        inputs.disko.nixosModules.disko
        inputs.lanzaboote.nixosModules.lanzaboote
      ];

      # Windows owns the partition table; disko gets single partitions and only formats one that holds no file system.
      disko.devices.disk.boot = {
        device = "/dev/disk/by-partuuid/ec2d320b-d13e-41ae-8d6e-ebea5dc80039";
        content = {
          type = "filesystem";
          format = "vfat";
          mountpoint = "/boot";
          mountOptions = [ "umask=0077" ];
        };
      };

      disko.devices.disk.nixos = {
        device = "/dev/disk/by-partlabel/nixos";
        content = {
          type = "btrfs";
          subvolumes = {
            "/root" = {
              mountpoint = "/";
              inherit mountOptions;
            };
            "/home" = {
              mountpoint = "/home";
              inherit mountOptions;
            };
            "/nix" = {
              mountpoint = "/nix";
              inherit mountOptions;
            };
            "/swap" = {
              mountpoint = "/.swapvol";
              swap.swapfile.size = "16G";
            };
          };
        };
      };

      environment.systemPackages = [ pkgs.sbctl ];

      boot.lanzaboote = {
        enable = true;
        pkiBundle = "/var/lib/sbctl";
        configurationLimit = 10;
        autoGenerateKeys.enable = true;
        autoEnrollKeys = {
          enable = true;
          autoReboot = true;
          includeFirmwareBuiltinKeys = true;
        };
      };

      # Lanzaboote installs only the system profile's generations, while comin deploys into a profile of its own.
      system.build.installBootLoader = lib.mkIf config.boot.lanzaboote.enable (
        lib.mkForce (
          lib.getExe (
            pkgs.writeShellApplication {
              name = "install-system-generation";
              runtimeInputs = [ config.nix.package ];
              text = ''
                nix-env --profile /nix/var/nix/profiles/system --set "$1"
                exec ${config.boot.loader.external.installHook} "$1"
              '';
            }
          )
        )
      );
    };
}
