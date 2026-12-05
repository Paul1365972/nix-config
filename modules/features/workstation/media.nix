_: {
  den.aspects.workstation = {
    nixos =
      { pkgs, ... }:
      {
        programs.steam.enable = true;
        programs.obs-studio.enable = true;

        environment.systemPackages = with pkgs; [
          qbittorrent
          (trackma.override { withGTK = true; })
          (prismlauncher.override {
            jdks = [
              jdk21
              jdk25
            ];
          })
          yt-dlp
          ffmpeg
          imagemagick
          blender
          gimp
          inkscape
          audacity
          shotcut
        ];
      };

    homeManager =
      { config, pkgs, ... }:
      {
        xdg.mimeApps.defaultApplicationPackages = [ config.programs.mpv.finalPackage ];

        programs.mpv = {
          enable = true;
          scripts = with pkgs.mpvScripts; [
            mpris
            uosc
            thumbfast
          ];
          config = {
            osc = false;
            osd-bar = false;
            hwdec = "auto-safe";
            save-position-on-quit = true;
          };
        };
      };
  };
}
