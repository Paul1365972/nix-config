_: {
  den.aspects.saber = {
    nixos =
      { pkgs, ... }:
      {
        boot.loader.systemd-boot.enable = true;
        boot.loader.efi.canTouchEfiVariables = true;

        boot.initrd.availableKernelModules = [
          "xhci_pci"
          "ahci"
          "usb_storage"
          "sd_mod"
        ];
        boot.kernelModules = [ "kvm-intel" ];

        hardware.cpu.intel.updateMicrocode = true;

        # VAAPI/QSV drivers for Jellyfin hardware transcoding on the iGPU.
        hardware.graphics = {
          enable = true;
          extraPackages = [ pkgs.intel-media-driver ];
        };

        environment.systemPackages = [ pkgs.libva-utils ];
      };
  };
}
