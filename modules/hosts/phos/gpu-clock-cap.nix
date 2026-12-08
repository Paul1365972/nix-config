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
      radeon890mDeviceId = "0x150e";
      gpu-clock-cap = pkgs.writeShellApplication {
        name = "gpu-clock-cap";
        runtimeInputs = [ config.services.power-profiles-daemon.package ];
        text = ''
          profile=$(powerprofilesctl get || true)
          for gpu in /sys/class/drm/card*/device; do
            [ "$(cat "$gpu/device" 2>/dev/null)" = ${radeon890mDeviceId} ] || continue
            if [ "$profile" = performance ]; then
              echo auto > "$gpu/power_dpm_force_performance_level"
            else
              echo manual > "$gpu/power_dpm_force_performance_level"
              echo "s 1 ${capMhz}" > "$gpu/pp_od_clk_voltage"
              echo c > "$gpu/pp_od_clk_voltage"
            fi
          done
        '';
      };
    in
    {
      systemd.services.gpu-clock-cap = {
        description = "Cap the Radeon 890M at ${capMhz} MHz, below its coil whine, outside the performance profile";
        wantedBy = [ "multi-user.target" ];
        after = [ "power-profiles-daemon.service" ];
        path = [
          pkgs.glib
          gpu-clock-cap
        ];
        serviceConfig.Restart = "always";
        script = ''
          gdbus monitor --system \
            --dest org.freedesktop.UPower.PowerProfiles \
            --object-path /org/freedesktop/UPower/PowerProfiles |
            while read -r _; do gpu-clock-cap; done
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
