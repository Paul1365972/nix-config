_: {
  den.aspects.hyprland-desktop.nixos =
    { pkgs, ... }:
    {
      programs.hyprland = {
        enable = true;
        withUWSM = true;
      };

      services.greetd = {
        enable = true;
        settings.default_session = {
          command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --cmd 'uwsm start hyprland-uwsm.desktop'";
          user = "greeter";
        };
      };

      xdg.portal = {
        extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
        config.hyprland.default = [
          "hyprland"
          "gtk"
        ];
      };

      environment.sessionVariables.NIXOS_OZONE_WL = "1";
      programs.dconf.enable = true;
    };
}
