{ inputs, ... }:
{
  flake-file.inputs.nixos-hardware.url = "github:NixOS/nixos-hardware";

  den.aspects.phos.nixos = {
    imports = [ inputs.nixos-hardware.nixosModules.framework-16-amd-ai-300-series ];

    hardware.enableRedistributableFirmware = true;
    services.fprintd.enable = false;
    services.power-profiles-daemon.enable = true;
    services.upower.enable = true;
    services.logind.settings.Login = {
      HandleLidSwitch = "suspend";
      HandleLidSwitchExternalPower = "lock";
    };

    boot.zswap = {
      enable = true;
      compressor = "zstd";
      maxPoolPercent = 10;
    };
  };
}
