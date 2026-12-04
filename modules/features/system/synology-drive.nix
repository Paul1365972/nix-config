_: {
  den.aspects.synology-drive.homeManager = { lib, pkgs, ... }: {
    home.packages = [ pkgs.synology-drive-client ];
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
