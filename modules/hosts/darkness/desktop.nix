_: {
  den.aspects.darkness.provides.desktop = {
    nixos =
      { pkgs, ... }:
      {
        hardware.graphics.enable = true;
        programs.dconf.enable = true;
        programs.labwc.enable = true;
        services.greetd.enable = true;
        services.blueman.enable = true;

        security.polkit.extraConfig = ''
          polkit.addRule(function(action, subject) {
            if ((action.id == "org.freedesktop.login1.power-off" ||
                 action.id == "org.freedesktop.login1.power-off-multiple-sessions" ||
                 action.id == "org.freedesktop.login1.reboot" ||
                 action.id == "org.freedesktop.login1.reboot-multiple-sessions") &&
                subject.isInGroup("users")) {
              return polkit.Result.YES;
            }
          });
        '';

        environment.systemPackages = with pkgs; [
          chromium
          thunar
          papirus-icon-theme
        ];

        fonts.packages = with pkgs; [
          noto-fonts
          noto-fonts-cjk-sans
          font-awesome
        ];
      };

    homeManager =
      { pkgs, lib, ... }:
      let
        moonlight = lib.getExe pkgs.moonlight-qt;
        graphicalSession = {
          PartOf = [ "graphical-session.target" ];
          After = [ "graphical-session.target" ];
        };
      in
      {
        xdg.enable = true;
        dconf.enable = true;

        gtk = {
          enable = true;
          theme.name = "Adwaita-dark";
        };

        qt = {
          enable = true;
          platformTheme.name = "qtct";
        };

        wayland.windowManager.labwc = {
          enable = true;
          rc = {
            focus = {
              followMouse = "no";
              raiseOnFocus = "yes";
            };
            theme = {
              name = "Clearlooks";
              cornerRadius = 0;
            };
            cursor.theme = "default";
            keyboard = {
              repeatRate = 25;
              repeatDelay = 300;
              keybind = [
                {
                  "@key" = "A-Tab";
                  action."@name" = "NextWindow";
                }
                {
                  "@key" = "A-S-Tab";
                  action."@name" = "PreviousWindow";
                }
                {
                  "@key" = "A-F4";
                  action."@name" = "Close";
                }
              ];
            };
            resistance.screenEdgeStrength = 20;
            placement.policy = "center";
            desktops = {
              number = 1;
              popupTime = 0;
            };
            libinput.device = {
              "@category" = "default";
              naturalScroll = "no";
            };
            core.gap = 0;
          };
          environment = [
            "NIXOS_OZONE_WL=1"
            "QT_QPA_PLATFORM=wayland"
            "QT_WAYLAND_DISABLE_WINDOWDECORATION=1"
            "QT_AUTO_SCREEN_SCALE_FACTOR=1"
            "GDK_BACKEND=wayland"
            "XCURSOR_SIZE=24"
            "XCURSOR_THEME=default"
          ];
        };

        # wlshm avoids the GBM fd-leak on Pi-class GPUs.
        programs.mpv = {
          enable = true;
          config.vo = "wlshm";
        };

        systemd.user.services = {
          swaybg = {
            Unit = graphicalSession // {
              Description = "Wallpaper";
            };
            Service = {
              ExecStart = "${lib.getExe pkgs.swaybg} -i ${./assets/megumin_wallpaper.png} -m fill";
              Restart = "on-failure";
            };
            Install.WantedBy = [ "graphical-session.target" ];
          };

          chromium = {
            Unit = graphicalSession // {
              Description = "Kiosk browser";
            };
            Service = {
              ExecStart = "${lib.getExe pkgs.chromium} --restore-last-session --disable-session-crashed-bubble --password-store=basic";
              Restart = "on-failure";
              RestartSec = 2;
            };
            Install.WantedBy = [ "graphical-session.target" ];
          };

          moonlight = {
            Unit = graphicalSession // {
              Description = "Moonlight";
            };
            Service.ExecStart = moonlight;
          };

          # Both instances rewrite the shared host list, pairing certificates included.
          moonlight-stream = {
            Unit = graphicalSession // {
              Description = "Stream phos";
              Conflicts = [ "moonlight.service" ];
              After = graphicalSession.After ++ [ "moonlight.service" ];
            };
            Service.ExecStart = lib.concatStringsSep " " [
              "${moonlight} stream phos.echidna-ghost.ts.net Desktop"
              "--resolution 1280x800 --fps 60 --bitrate 20000"
              # The Pi 5 has no hardware H.264 decoder; probing for one stalls the stream start.
              "--video-codec H.264 --video-decoder software"
              "--display-mode fullscreen --absolute-mouse --capture-system-keys fullscreen"
            ];
          };

          gamecube = {
            Unit = graphicalSession // {
              Description = "GameCube";
              Wants = [ "gamecube-sound.service" ];
            };
            Service.ExecStart = lib.concatStringsSep " " [
              "${lib.getExe pkgs.mpv} av://v4l2:/dev/v4l/by-id/usb-MACROSILICON_USB_Video-video-index0"
              "--demuxer-lavf-o=input_format=mjpeg,video_size=1280x720,framerate=60"
              # Presenting on the projector's frame callbacks queues captured frames, up to 0.9 s behind.
              "--profile=low-latency --untimed --wayland-internal-vsync=no"
              # The SCART converter stretches the 4:3 picture to 16:9.
              "--video-aspect-override=4:3 --fullscreen --title=GameCube --quiet"
            ];
          };
        };
      };
  };
}
