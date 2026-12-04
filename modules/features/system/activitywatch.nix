_: {
  den.aspects.activitywatch.homeManager = { lib, pkgs, ... }: {
    services.activitywatch = {
      enable = true;
      package = pkgs.aw-server-rust;
      watchers.awatcher.package = pkgs.awatcher;
    };

    systemd.user.services.activitywatch-watcher-awatcher = {
      Unit = {
        After = [ "graphical-session.target" ];
        PartOf = [ "graphical-session.target" ];
      };
      Service = {
        Restart = "on-failure";
        RestartSec = 5;
      };
      Install.WantedBy = lib.mkForce [ "graphical-session.target" ];
    };
  };
}
