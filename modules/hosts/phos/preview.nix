{ lib, ... }:
let
  storeInterfaceMac = "52:54:00:12:34:99";
in
{
  den.aspects.phos.nixos.virtualisation.vmVariant =
    { pkgs, ... }:
    {
      virtualisation = {
        cores = 8;
        memorySize = 8192;
        diskImage = null;
        sharedDirectories = lib.mkForce { };
        resolution = {
          x = 1600;
          y = 1000;
        };
      };

      boot.lanzaboote.enable = lib.mkForce false;
      boot.zswap.enable = lib.mkForce false;
      services.comin.enable = lib.mkForce false;

      boot.initrd.kernelModules = [
        "overlay"
        "virtio_net"
        "9p"
        "9pnet"
        "9pnet_fd"
      ];

      # Mount the host WSL Nix store over 9P TCP so Windows QEMU boots directly without building a disk image.
      boot.initrd.systemd.services.mount-nix-ro-store = {
        description = "Mount host Nix store over 9P";
        wantedBy = [
          "sysroot-nix-store.mount"
          "initrd-fs.target"
        ];
        before = [
          "sysroot-nix-store.mount"
          "initrd-fs.target"
        ];
        after = [ "sysroot.mount" ];
        unitConfig.DefaultDependencies = false;
        path = with pkgs; [
          coreutils
          gnugrep
          gnused
          iproute2
          util-linux
        ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
        };
        script = ''
          mkdir -p /sysroot/nix/.ro-store
          specification=$(sed -n 's/.*nix_store_9p=\([^ ]*\).*/\1/p' /proc/cmdline)
          host=''${specification%:*}
          port=''${specification#*:}
          interface=""
          for _ in $(seq 1 50); do
            for candidate in /sys/class/net/*; do
              if [ "$(cat "$candidate/address" 2>/dev/null)" = "${storeInterfaceMac}" ]; then
                interface=$(basename "$candidate")
                break 2
              fi
            done
            sleep 0.1
          done
          ip link set "$interface" up
          ip addr add 10.0.3.15/24 dev "$interface"
          mount -t 9p -o "trans=tcp,port=$port,version=9p2000.L,aname=/nix/store,uname=paul,access=any,ro,cache=loose,msize=1048576" "$host" /sysroot/nix/.ro-store
        '';
      };

      networking.networkmanager.unmanaged = [ "mac:${storeInterfaceMac}" ];

      # The preview machine has no sops key, so it auto-logs in and uses a fixed unlock password.
      users.users.paul = {
        hashedPasswordFile = lib.mkForce null;
        password = "phos";
      };
      services.greetd.settings.initial_session = {
        user = "paul";
        command = "uwsm start hyprland-uwsm.desktop";
      };

      boot.kernelParams = [
        "console=ttyS0,115200"
        "console=tty0"
      ];
      services.getty.autologinUser = "root";

      home-manager.sharedModules = [
        {
          wayland.windowManager.hyprland.settings.monitor = lib.mkForce {
            output = "";
            scale = 1;
          };
        }
      ];
    };
}
