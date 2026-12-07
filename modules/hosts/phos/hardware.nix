{ inputs, ... }:
{
  flake-file.inputs.nixos-hardware.url = "github:NixOS/nixos-hardware";

  den.aspects.phos.nixos =
    { pkgs, ... }:
    {
      imports = [ inputs.nixos-hardware.nixosModules.framework-16-amd-ai-300-series ];

      hardware.enableRedistributableFirmware = true;
      services.fprintd.enable = false;
      services.power-profiles-daemon.enable = true;
      services.upower.enable = true;
      services.udev.extraRules = ''
        ACTION=="add|change", SUBSYSTEM=="power_supply", KERNEL=="BAT*", TEST=="charge_control_end_threshold", RUN+="${pkgs.coreutils}/bin/chgrp wheel $sys$devpath/charge_control_end_threshold", RUN+="${pkgs.coreutils}/bin/chmod g+w $sys$devpath/charge_control_end_threshold"
      '';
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
