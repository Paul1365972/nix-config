_: {
  den.aspects.darkness.provides.desktop.homeManager =
    { pkgs, lib, ... }:
    let
      mpv = lib.getExe pkgs.mpv;
      moonlight = lib.getExe pkgs.moonlight-qt;
      projector = "${lib.getExe pkgs.wlr-randr} --output HDMI-A-1";
      application = description: command: {
        Unit = {
          Description = description;
          PartOf = [ "graphical-session.target" ];
          After = [ "graphical-session.target" ];
        };
        Service.ExecStart = command;
      };
    in
    {
      # wlshm avoids the GBM fd-leak on Pi-class GPUs.
      programs.mpv = {
        enable = true;
        config.vo = "wlshm";
      };

      systemd.user.services = {
        chromium =
          lib.recursiveUpdate
            (application "Browser" "${lib.getExe pkgs.chromium} --restore-last-session --disable-session-crashed-bubble --password-store=basic")
            {
              Service = {
                Restart = "on-failure";
                RestartSec = 2;
              };
              Install.WantedBy = [ "graphical-session.target" ];
            };

        videos = application "Videos" "${mpv} --player-operation-mode=pseudo-gui";

        files = application "Files" "${pkgs.thunar}/bin/thunar";

        moonlight = application "Moonlight" moonlight;

        # Both instances rewrite the shared host list, pairing certificates included.
        moonlight-stream =
          lib.recursiveUpdate
            (application "Stream phos" (
              lib.concatStringsSep " " [
                "${moonlight} stream phos.echidna-ghost.ts.net Desktop"
                "--resolution 1280x800 --fps 60 --bitrate 20000"
                # The Pi 5 has no hardware H.264 decoder; probing for one stalls the stream start.
                "--video-codec H.264 --video-decoder software"
                "--display-mode fullscreen --absolute-mouse --capture-system-keys fullscreen"
              ]
            ))
            {
              Unit = {
                Conflicts = [ "moonlight.service" ];
                After = [
                  "graphical-session.target"
                  "moonlight.service"
                ];
              };
            };

        gamecube =
          lib.recursiveUpdate
            (application "GameCube" (
              lib.concatStringsSep " " [
                "${mpv} av://v4l2:/dev/v4l/by-id/usb-MACROSILICON_USB_Video-video-index0"
                "--demuxer-lavf-o=input_format=mjpeg,video_size=1280x720,framerate=50"
                # Presenting on the projector's frame callbacks queues captured frames, up to 0.9 s behind.
                "--profile=low-latency --untimed --wayland-internal-vsync=no"
                # The SCART converter stretches the 4:3 picture to 16:9.
                "--video-aspect-override=4:3 --fullscreen --quiet"
                "--title=GameCube --wayland-app-id=gamecube"
              ]
            ))
            {
              Unit.Wants = [ "gamecube-sound.service" ];
              # The SCART converter decodes the console's colours only in its 50 Hz mode, which stutters at the projector's 60 Hz.
              Service = {
                ExecStartPre = "${projector} --mode 1280x720@50Hz";
                ExecStopPost = "${projector} --preferred";
              };
            };
      };
    };
}
