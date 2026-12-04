_: {
  den.aspects.sunshine.nixos = {
    services.sunshine = {
      enable = true;
      settings = {
        capture = "wlr";
        origin_web_ui_allowed = "pc";
      };
      applications.apps = [ { name = "Desktop"; } ];
    };

    networking.firewall.interfaces.tailscale0 = {
      allowedTCPPorts = [
        47984
        47989
        48010
      ];
      allowedUDPPorts = [
        47998
        47999
        48000
        48002
        48010
      ];
    };
  };
}
