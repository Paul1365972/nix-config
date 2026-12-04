_: {
  den.aspects.shell = {
    nixos.security.pam.services = {
      quickshell.enableGnomeKeyring = true;
      hyprlock.enableGnomeKeyring = true;
    };

    homeManager =
      { lib, pkgs, ... }:
      let
        tools = with pkgs; [
          brightnessctl
          cava
          cliphist
          dconf
          findutils
          hyprsunset
          libqalculate
          procps
          wl-clipboard
          xdg-utils
        ];
        quickshell = pkgs.symlinkJoin {
          name = "quickshell-phos";
          paths = [ pkgs.quickshell ];
          nativeBuildInputs = [ pkgs.makeWrapper ];
          postBuild = ''
            wrapProgram $out/bin/quickshell \
              --prefix PATH : ${lib.makeBinPath tools} \
              --set QS_ICON_THEME Papirus-Dark
          '';
          meta.mainProgram = "quickshell";
        };
      in
      {
        programs.quickshell = {
          enable = true;
          package = quickshell;
          configs.phos = ./phos;
          activeConfig = "phos";
          systemd.enable = true;
        };

        home.packages = tools;

        programs.hyprlock = {
          enable = true;
          settings.input-field = [ { monitor = ""; } ];
        };
      };
  };
}
