_: {
  den.aspects.sunshine.nixos.services.sunshine = {
    enable = true;
    openFirewall = true;
    settings = {
      capture = "wlr";
      origin_web_ui_allowed = "pc";
    };
    applications.apps = [ { name = "Desktop"; } ];
  };
}
