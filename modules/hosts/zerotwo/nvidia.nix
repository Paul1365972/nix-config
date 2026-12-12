_: {
  den.aspects.zerotwo.provides.nvidia.nixos =
    { config, ... }:
    {
      services.xserver.videoDrivers = [ "nvidia" ];

      hardware.nvidia = {
        # The GTX 980M is a Maxwell card, which the 580 branch is the last to support.
        package = config.boot.kernelPackages.nvidiaPackages.legacy_580;
        open = false;
        prime = {
          offload.enable = true;
          offload.enableOffloadCmd = true;
          intelBusId = "PCI:0:2:0";
          nvidiaBusId = "PCI:1:0:0";
        };
      };
    };
}
