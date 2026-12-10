_: {
  den.aspects.darkness.provides.desktop = {
    nixos =
      { pkgs, ... }:
      {
        hardware.graphics.enable = true;
        programs.dconf.enable = true;
        programs.labwc.enable = true;
        services.greetd.enable = true;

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
          nunito
          material-symbols
          noto-fonts
          noto-fonts-cjk-sans
        ];
      };

    homeManager =
      {
        config,
        pkgs,
        lib,
        ...
      }:
      let
        cursor = {
          name = "Bibata-Modern-Classic";
          size = 32;
        };
        bind = key: action: {
          "@key" = key;
          inherit action;
        };
        execute = command: {
          "@name" = "Execute";
          "@command" = command;
        };
        wpctl = lib.getExe' pkgs.wireplumber "wpctl";
        volume = change: execute "${wpctl} set-volume --limit 1 @DEFAULT_AUDIO_SINK@ ${change}";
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

        home.pointerCursor = cursor // {
          enable = true;
          package = pkgs.bibata-cursors;
          gtk.enable = true;
        };

        programs.quickshell = {
          enable = true;
          configs.darkness = ./shell;
          activeConfig = "darkness";
          systemd.enable = true;
        };

        systemd.user.services.quickshell.Unit = {
          PartOf = [ "graphical-session.target" ];
          X-Restart-Triggers = [ "${config.programs.quickshell.configs.darkness}" ];
        };

        wayland.windowManager.labwc = {
          enable = true;
          rc = {
            focus = {
              followMouse = "no";
              raiseOnFocus = "yes";
            };
            theme = {
              cornerRadius = 0;
              titlebar.layout = ":close";
              font = {
                name = "Nunito";
                size = 16;
                weight = "bold";
              };
            };
            keyboard = {
              repeatRate = 25;
              repeatDelay = 300;
              keybind = [
                (
                  bind "Super_L" (
                    execute "${lib.getExe config.programs.quickshell.package} --config darkness ipc call home toggle"
                  )
                  // {
                    "@onRelease" = "yes";
                  }
                )
                (bind "A-Tab" { "@name" = "NextWindow"; })
                (bind "A-S-Tab" { "@name" = "PreviousWindow"; })
                (bind "A-F4" { "@name" = "Close"; })
                (bind "XF86AudioRaiseVolume" (volume "5%+"))
                (bind "XF86AudioLowerVolume" (volume "5%-"))
                (bind "XF86AudioMute" (execute "${wpctl} set-mute @DEFAULT_AUDIO_SINK@ toggle"))
              ];
            };
            windowRules.windowRule = {
              "@identifier" = "*";
              "@type" = "normal";
              action."@name" = "Maximize";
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
            "XCURSOR_SIZE=${toString cursor.size}"
            "XCURSOR_THEME=${cursor.name}"
          ];
        };

        xdg.configFile."labwc/themerc-override".text = ''
          border.width: 2
          window.titlebar.padding.width: 12
          window.titlebar.padding.height: 8
          window.button.width: 40
          window.button.height: 32
          window.label.text.justify: left
          window.active.border.color: #2a2224
          window.active.title.bg.color: #2a2224
          window.active.label.text.color: #f4ece1
          window.active.button.unpressed.image.color: #f4ece1
          window.inactive.border.color: #2a2224
          window.inactive.title.bg.color: #2a2224
          window.inactive.label.text.color: #bcaba1
          window.inactive.button.unpressed.image.color: #bcaba1
          osd.bg.color: #2a2224
          osd.border.color: #5a4a4e
          osd.label.text.color: #f4ece1
          osd.window-switcher.style-classic.item.active.border.color: #c8473f
          osd.window-switcher.style-classic.item.active.bg.color: #c8473f
        '';
      };
  };
}
