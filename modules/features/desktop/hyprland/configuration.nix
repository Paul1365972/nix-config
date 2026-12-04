{
  den.aspects.hyprland-desktop.homeManager = {
    wayland.windowManager.hyprland = {
      enable = true;
      package = null;
      portalPackage = null;
      systemd.enable = false;
      configType = "lua";
      settings.monitor = [
        {
          output = "eDP-1";
          mode = "highrr";
          scale = 1.6;
        }
        {
          output = "";
          mode = "highrr";
        }
      ];
      extraLuaFiles = {
        look = ./lua/look.lua;
        input = ./lua/input.lua;
        binds = ./lua/binds.lua;
        rules = ./lua/rules.lua;
      };
    };
  };
}
