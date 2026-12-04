_: {
  den.aspects.kitty.homeManager = {
    programs.kitty = {
      enable = true;
      font = {
        name = "JetBrainsMono Nerd Font";
        size = 11;
      };
      settings = {
        window_padding_width = 10;
        confirm_os_window_close = 0;
        enable_audio_bell = false;
        cursor_trail = 3;
        tab_bar_style = "powerline";
      };
      # The shell writes this file whenever the theme changes.
      extraConfig = "include phos-theme.conf";
    };
  };
}
