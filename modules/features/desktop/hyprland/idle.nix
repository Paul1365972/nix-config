_: {
  den.aspects.hyprland-desktop.homeManager = {
    services.hypridle = {
      enable = true;
      settings = {
        general = {
          lock_cmd = "qs -c phos ipc call lock lock || pidof hyprlock || hyprlock";
          inhibit_sleep = 3;
          before_sleep_cmd = "loginctl lock-session";
          after_sleep_cmd = "hyprctl dispatch 'hl.dsp.dpms({ action = \"on\" })'";
        };
        listener = [
          {
            timeout = 300;
            on-timeout = "loginctl lock-session";
          }
          {
            timeout = 330;
            on-timeout = "hyprctl dispatch 'hl.dsp.dpms({ action = \"off\" })'";
            on-resume = "hyprctl dispatch 'hl.dsp.dpms({ action = \"on\" })'";
          }
          {
            timeout = 1800;
            on-timeout = "systemd-ac-power || systemctl suspend";
          }
        ];
      };
    };
  };
}
