_: {
  den.aspects.darkness.provides.desktop = {
    homeManager =
      { pkgs, lib, ... }:
      let
        moonlight = lib.getExe pkgs.moonlight-qt;
        graphicalSessionUnit = {
          PartOf = [ "graphical-session.target" ];
          After = [ "graphical-session.target" ];
        };
      in
      {
        systemd.user.services.moonlight = {
          Unit = graphicalSessionUnit // {
            Description = "Moonlight";
          };
          Service.ExecStart = moonlight;
        };

        # Both instances rewrite the shared host list, pairing certificates included.
        systemd.user.services.moonlight-stream = {
          Unit = graphicalSessionUnit // {
            Description = "Stream phos";
            Conflicts = [ "moonlight.service" ];
            After = graphicalSessionUnit.After ++ [ "moonlight.service" ];
          };
          Service.ExecStart = lib.concatStringsSep " " [
            "${moonlight} stream phos.echidna-ghost.ts.net Desktop"
            "--resolution 1280x800 --fps 60 --bitrate 20000"
            # The Pi 5 has no hardware H.264 decoder; probing for one stalls the stream start.
            "--video-codec H.264 --video-decoder software"
            "--display-mode fullscreen --absolute-mouse --capture-system-keys fullscreen"
          ];
        };
      };
  };
}
