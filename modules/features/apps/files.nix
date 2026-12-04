_: {
  den.aspects.files = {
    nixos = { pkgs, ... }: {
      environment.systemPackages = with pkgs; [
        nautilus
        loupe
        file-roller
        _7zz
        unar
      ];
    };

    homeManager = { pkgs, ... }: {
      xdg.userDirs = {
        enable = true;
        createDirectories = true;
      };

      xdg.mimeApps = {
        enable = true;
        defaultApplicationPackages = [
          pkgs.loupe
          pkgs.file-roller
        ];
        defaultApplications = {
          "x-scheme-handler/http" = "google-chrome.desktop";
          "x-scheme-handler/https" = "google-chrome.desktop";
          "application/pdf" = "google-chrome.desktop";
          "application/xhtml+xml" = "google-chrome.desktop";
          "text/html" = "google-chrome.desktop";
          "audio/*" = "mpv.desktop";
          "video/*" = "mpv.desktop";
          "application/ogg" = "mpv.desktop";
          "text/*" = "code.desktop";
          "application/json" = "code.desktop";
          "application/yaml" = "code.desktop";
          "inode/directory" = "org.gnome.Nautilus.desktop";
        };
      };
    };
  };
}
