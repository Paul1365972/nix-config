_: {
  den.aspects.workstation.homeManager =
    { lib, pkgs, ... }:
    {
      home.packages = [ pkgs.synology-drive-client ];

      services.protonmail-bridge.enable = true;
      services.udiskie = {
        enable = true;
        tray = "never";
        settings.notifications = {
          timeout = 4;
          device_added = false;
          device_removed = false;
        };
      };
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

      systemd.user.services.synology-drive = {
        Unit = {
          Description = "Synology Drive Client";
          After = [ "graphical-session.target" ];
          PartOf = [ "graphical-session.target" ];
        };
        Service = {
          Type = "oneshot";
          RemainAfterExit = true;
          Environment = "QT_QPA_PLATFORM=xcb";
          ExecStart = "${lib.getExe pkgs.synology-drive-client} start";
          ExecStop = "${lib.getExe pkgs.synology-drive-client} stop";
        };
        Install.WantedBy = [ "graphical-session.target" ];
      };
    };
}
