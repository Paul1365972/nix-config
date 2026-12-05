{ lib, ... }:
{
  den.aspects.phos.nixos.virtualisation.vmVariant = {
    virtualisation = {
      cores = 8;
      memorySize = 8192;
      qemu.options = [ "-device virtio-vga,xres=2560,yres=1600" ];
    };

    boot.lanzaboote.enable = lib.mkForce false;
    boot.zswap.enable = lib.mkForce false;
    services.comin.enable = lib.mkForce false;

    # The machine holds no key for the secrets, so it logs in by itself and unlocks with this password.
    users.users.paul = {
      hashedPasswordFile = lib.mkForce null;
      password = "phos";
    };
    services.greetd.settings.initial_session = {
      user = "paul";
      command = "uwsm start hyprland-uwsm.desktop";
    };
    # The preview script drives a root shell on the serial port.
    boot.kernelParams = [
      "console=ttyS0,115200"
      "console=tty0"
    ];
    services.getty.autologinUser = "root";

    home-manager.sharedModules = [
      {
        wayland.windowManager.hyprland.settings.monitor = lib.mkForce {
          output = "";
          scale = 1.6;
        };
      }
    ];
  };
}
