_: {
  den.aspects.workstation-services = {
    nixos = { pkgs, ... }: {
      networking.networkmanager.plugins = [ pkgs.networkmanager-openvpn ];
      services.gnome.gnome-keyring.enable = true;
      services.gvfs.enable = true;
      services.udisks2.enable = true;
    };

    homeManager.services = {
      hyprpolkitagent.enable = true;
      protonmail-bridge.enable = true;
      udiskie = {
        enable = true;
        tray = "never";
      };
    };
  };
}
