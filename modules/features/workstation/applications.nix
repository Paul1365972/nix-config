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

        environment.systemPackages = with pkgs; [
          (google-chrome.override { commandLineArgs = "--password-store=gnome-libsecret"; })
          (vscode.override { commandLineArgs = "--password-store=gnome-libsecret"; })
          inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.t3code
          chatgpt
          firefox
          vesktop
          protonmail-desktop
          proton-pass
          proton-pass-cli
          proton-vpn
          libreoffice
          nautilus
          loupe
          file-roller
          gnome-calculator
          snapshot
        ];
      };

    homeManager =
      { pkgs, ... }:
      {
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
            "text/plain" = "code.desktop";
            "application/json" = "code.desktop";
            "application/yaml" = "code.desktop";
            "inode/directory" = "org.gnome.Nautilus.desktop";
          };
        };
      };
  };
}
