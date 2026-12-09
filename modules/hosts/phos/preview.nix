{ lib, ... }:
let
  storeInterfaceMac = "52:54:00:12:34:99";
  storeInterface = "store";
  storeInterfaceDevice = "sys-subsystem-net-devices-${storeInterface}.device";
in
{
  den.aspects.phos.nixos.virtualisation.vmVariant =
    { pkgs, ... }:
    {
      virtualisation = {
        cores = 8;
        memorySize = 8192;
        diskImage = null;
        writableStore = false;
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
        "virtio_net"
        "nfsv4"
      ];

      boot.initrd.systemd.network.links."10-${storeInterface}" = {
        matchConfig.MACAddress = storeInterfaceMac;
        linkConfig.Name = storeInterface;
      };

      # Mount the host WSL Nix store over in-kernel NFSv4.2 so Windows QEMU boots fast with full client caching and parallel streams.
      boot.initrd.systemd.services.mount-nix-ro-store = {
        description = "Mount host Nix store over NFSv4.2";
        wantedBy = [
          "sysroot-nix-store.mount"
          "initrd-fs.target"
        ];
        before = [
          "sysroot-nix-store.mount"
          "initrd-fs.target"
        ];
        requires = [ storeInterfaceDevice ];
        after = [
          "sysroot.mount"
          storeInterfaceDevice
        ];
        unitConfig.DefaultDependencies = false;
        path = with pkgs; [
          coreutils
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
          host=$(sed -n 's/.*nix_store_nfs=\([^ ]*\).*/\1/p' /proc/cmdline)
          ip link set ${storeInterface} up
          ip addr add 10.0.3.15/24 dev ${storeInterface}
          if [ "$host" != "10.0.3.2" ]; then
            ip route add "$host/32" via 10.0.3.2 dev ${storeInterface}
          fi
          mount -t nfs4 -o "ro,vers=4.2,proto=tcp,nconnect=8,nocto,acregmin=3600,acdirmin=3600,lookupcache=all,rsize=1048576,wsize=1048576,clientaddr=10.0.3.15,addr=$host" "$host:/" /sysroot/nix/.ro-store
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

      systemd.services."serial-getty@hvc0".enable = false;
      systemd.services.preview-backdoor = {
        description = "Run commands from the preview host on the virtio console";
        wantedBy = [ "dev-hvc0.device" ];
        bindsTo = [ "dev-hvc0.device" ];
        after = [ "dev-hvc0.device" ];
        script = ''
          . /etc/profile
          exec < /dev/hvc0 > /dev/hvc0 2>&1
          stty raw -echo
          exec bash --norc /dev/hvc0
        '';
      };

      users.users.paul.extraGroups = [ "dialout" ];

      home-manager.sharedModules = [
        {
          systemd.user.services.preview-desktop-ready = {
            Unit = {
              Description = "Tell the preview host that the desktop is up";
              After = [ "quickshell.service" ];
            };
            Service = {
              Type = "oneshot";
              ExecStart = "${pkgs.coreutils}/bin/echo desktop-is-up";
              StandardOutput = "file:/dev/ttyS1";
            };
            Install.WantedBy = [ "quickshell.service" ];
          };

          wayland.windowManager.hyprland = {
            settings.monitor = lib.mkForce {
              output = "";
              scale = 1;
            };
            extraConfig = lib.mkAfter ''
              hl.config({ quirks = { skip_non_kms_dmabuf_formats = false } })
            '';
          };
          services.hypridle.enable = lib.mkForce false;
        }
      ];
    };
}
