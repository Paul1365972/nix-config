_: {
  den.aspects.theme = {
    nixos =
      { pkgs, ... }:
      {
        fonts = {
          packages = with pkgs; [
            inter
            nunito
            fraunces
            departure-mono
            material-symbols
            nerd-fonts.jetbrains-mono
            noto-fonts
            noto-fonts-cjk-sans
            noto-fonts-color-emoji
          ];
          fontconfig.defaultFonts = {
            sansSerif = [
              "Inter"
              "Noto Sans CJK JP"
            ];
            serif = [
              "Noto Serif"
              "Noto Sans CJK JP"
            ];
            monospace = [ "JetBrainsMono Nerd Font" ];
            emoji = [ "Noto Color Emoji" ];
          };
        };
      };

    homeManager =
      { config, pkgs, ... }:
      let
        # The shell writes this file whenever the look changes.
        shellColors =
          version: ''@import url("file://${config.xdg.configHome}/gtk-${version}/phos-colors.css");'';
      in
      {
        home.pointerCursor = {
          enable = true;
          package = pkgs.bibata-cursors;
          name = "Bibata-Modern-Classic";
          size = 24;
          gtk.enable = true;
          hyprcursor.enable = true;
        };

        gtk = {
          enable = true;
          theme = {
            package = pkgs.adw-gtk3;
            name = "adw-gtk3-dark";
          };
          iconTheme = {
            package = pkgs.papirus-icon-theme;
            name = "Papirus-Dark";
          };
          font = {
            name = "Inter";
            size = 11;
          };
          gtk3.extraCss = shellColors "3.0";
          gtk4.extraCss = shellColors "4.0";
        };

        qt = {
          enable = true;
          platformTheme.name = "gtk3";
        };

        dconf.settings."org/gnome/desktop/interface" = {
          color-scheme = "prefer-dark";
          monospace-font-name = "JetBrainsMono Nerd Font 11";
        };
      };
  };
}
