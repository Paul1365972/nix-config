{ lib, ... }:
{
  den.aspects.phos.nixos.virtualisation.vmVariant = {
    virtualisation = {
      cores = 8;
      memorySize = 8192;
      qemu.options = [ "-device virtio-vga,xres=1920,yres=1200" ];
    };

    boot.lanzaboote.enable = lib.mkForce false;
    boot.zswap.enable = lib.mkForce false;
    services.comin.enable = lib.mkForce false;

    # The machine holds no key for the secrets, so nobody has a password to type.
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
        # QEMU reports a 100 DPI monitor, for which automatic scaling picks 1.
        wayland.windowManager.hyprland.settings.monitor = lib.mkForce {
          output = "";
          scale = 1.5;
        };
      }
    ];
  };
}
