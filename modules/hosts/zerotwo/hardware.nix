_: {
  den.aspects.zerotwo.nixos =
    { pkgs, ... }:
    {
      boot.loader.systemd-boot = {
        enable = true;
        bootCounting.enable = true;
      };
      boot.loader.efi.canTouchEfiVariables = true;

      # Nobody sees this machine's console: a boot that fails restarts, so boot counting falls back to the previous generation.
      boot.kernelParams = [
        "boot.panic_on_fail"
        "panic=15"
      ];
      systemd.settings.Manager = {
        RuntimeWatchdogSec = "60s";
        RebootWatchdogSec = "5min";
      };

      boot.initrd.availableKernelModules = [
        "xhci_pci"
        "ahci"
        "nvme"
        "usbhid"
        "uas"
        "sd_mod"
      ];
      boot.kernelModules = [ "kvm-intel" ];

      hardware.enableRedistributableFirmware = true;
      hardware.cpu.intel.updateMicrocode = true;

      hardware.graphics = {
        enable = true;
        extraPackages = [ pkgs.intel-media-driver ];
      };
    };
}
