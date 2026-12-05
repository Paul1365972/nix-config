_: {
  den.aspects.theme = {
    nixos =
      { pkgs, ... }:
      {
        fonts = {
          packages = with pkgs; [
            inter
            rubik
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
      { pkgs, ... }:
      {
        home.packages = [ pkgs.adw-gtk3 ];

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
          iconTheme = {
            package = pkgs.papirus-icon-theme;
            name = "Papirus-Dark";
          };
          font = {
            name = "Inter";
            size = 11;
          };
        };

        qt = {
          enable = true;
          platformTheme.name = "gtk3";
        };

        dconf.settings."org/gnome/desktop/interface".monospace-font-name = "JetBrainsMono Nerd Font 11";
      };
  };
}
