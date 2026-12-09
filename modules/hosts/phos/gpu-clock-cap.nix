_: {
  den.aspects.phos.nixos =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      capMhz = toString 1200;
      radeon890m = "/sys/bus/pci/devices/0000:c1:00.0";
      powerProfiles = "power-profiles-daemon.service";
      gpu-clock-cap = pkgs.writeShellApplication {
        name = "gpu-clock-cap";
        runtimeInputs = [ config.services.power-profiles-daemon.package ];
        text = ''
          if [ "$(powerprofilesctl get)" = performance ]; then
            echo auto > ${radeon890m}/power_dpm_force_performance_level
          else
            echo manual > ${radeon890m}/power_dpm_force_performance_level
            echo "s 1 ${capMhz}" > ${radeon890m}/pp_od_clk_voltage
            echo c > ${radeon890m}/pp_od_clk_voltage
          fi
        '';
      };
    in
    {
      systemd.services.gpu-clock-cap = {
        description = "Cap the Radeon 890M at ${capMhz} MHz, below its coil whine, outside the performance profile";
        wantedBy = [
          "multi-user.target"
          powerProfiles
        ];
        bindsTo = [ powerProfiles ];
        after = [ powerProfiles ];
        path = [
          pkgs.glib
          gpu-clock-cap
        ];
        script = ''
          while read -r _; do gpu-clock-cap; done < <(
            gdbus monitor --system \
              --dest org.freedesktop.UPower.PowerProfiles \
              --object-path /org/freedesktop/UPower/PowerProfiles
          )
          wait "$!"
        '';
      };

      systemd.services.gpu-clock-cap-resume = {
        description = "Reapply the Radeon 890M clock cap after resume";
        wantedBy = [ "sleep.target" ];
        before = [ "sleep.target" ];
        unitConfig.StopWhenUnneeded = true;
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          ExecStop = lib.getExe gpu-clock-cap;
        };
      };
    };
}
