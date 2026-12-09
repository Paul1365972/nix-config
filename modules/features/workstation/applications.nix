{ inputs, ... }:
{
  den.aspects.workstation = {
    nixos =
      { pkgs, ... }:
      {
        networking.networkmanager.plugins = [ pkgs.networkmanager-openvpn ];
        services.gnome.gnome-keyring.enable = true;
        services.gvfs.enable = true;
        services.udisks2.enable = true;
        programs.gnome-disks.enable = true;
        programs.seahorse.enable = true;
        xdg.portal.xdgOpenUsePortal = true;
        environment.sessionVariables.PROTON_PASS_LINUX_KEYRING = "dbus";

        environment.systemPackages = with pkgs; [
          inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.t3code
          chatgpt
          firefox
          protonmail-desktop
          proton-pass
          proton-pass-cli
          proton-vpn
          libreoffice
          hunspellDicts.de_DE
          hunspellDicts.en_US
          nautilus
          loupe
          file-roller
          gnome-calculator
          snapshot
        ];
      };

    homeManager =
      { pkgs, ... }:
      let
        autostart =
          name: exec:
          "${
            pkgs.makeDesktopItem {
              inherit name exec;
              desktopName = name;
            }
          }/share/applications/${name}.desktop";
      in
      {
        xdg.userDirs = {
          enable = true;
          createDirectories = true;
        };

        xdg.autostart = {
          enable = true;
          entries = [
            (autostart "steam" "steam -silent")
            (autostart "protonvpn" "protonvpn-app --start-minimized")
          ];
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
            "text/plain" = "code.desktop";
            "application/json" = "code.desktop";
            "application/yaml" = "code.desktop";
            "text/x-shellscript" = "code.desktop";
            "inode/directory" = "org.gnome.Nautilus.desktop";
            "inode/mount-point" = "org.gnome.Nautilus.desktop";
          };
        };
      };
  };
}
