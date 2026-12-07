_: {
  den.aspects.shell =
    { host, ... }:
    let
      inherit ((builtins.head (builtins.attrValues host.users))) userName;
      buildShell =
        pkgs:
        pkgs.runCommand "phos-shell"
          {
            nativeBuildInputs = [ pkgs.qt6.qtshadertools ];
          }
          ''
            cp -r ${./phos} $out
            chmod -R u+w $out
            mkdir $out/data
            ln -s ${pkgs.cldr-annotations}/share/unicode/cldr/common/annotations/en.xml $out/data/emoji.xml
            ln -s ${pkgs.cldr-annotations}/share/unicode/cldr/common/annotationsDerived/en.xml $out/data/emoji-derived.xml
            ln -s ${pkgs.sound-theme-freedesktop}/share/sounds/freedesktop/stereo/alarm-clock-elapsed.oga $out/data/timer-finished.oga
            for shader in "$out"/shaders/*.frag; do
              qsb --qt6 -o "$shader.qsb" "$shader"
            done
          '';
    in
    {
      nixos =
        { lib, pkgs, ... }:
        let
          phosShell = buildShell pkgs;
        in
        {
          services.greetd = {
            enable = true;
            settings.default_session.command = lib.concatStringsSep " " [
              "env GREETER_USER=${userName} QT_SCALE_FACTOR=1.6 QT_WAYLAND_DISABLE_WINDOWDECORATION=1"
              "${lib.getExe pkgs.cage} -s --"
              "${lib.getExe pkgs.quickshell} --path ${phosShell}/greeter.qml"
            ];
          };

          systemd.tmpfiles.rules = [
            "d /var/lib/phos-greeter 0755 ${userName} users -"
          ];

          security.pam.services.quickshell = { };

          hardware.i2c.enable = true;
        };

      user.extraGroups = [ "i2c" ];

      homeManager =
        { pkgs, ... }:
        let
          phosShell = buildShell pkgs;
        in
        {
          home.packages = with pkgs; [
            brightnessctl
            ddcutil
            cava
            hyprsunset
            libqalculate
            wl-clipboard
            libnotify
            xdg-utils
            zenity
            slurp
            wl-screenrec
            wtype
            (writeShellApplication {
              name = "camera-watch";
              runtimeInputs = [
                inotify-tools
                findutils
                coreutils
                procps
              ];
              text = ''
                shopt -s nullglob

                report() {
                  local holders=() process
                  while read -r process; do
                    if [[ -r /proc/$process/comm ]]; then
                      holders+=("$(< "/proc/$process/comm")")
                    fi
                  done < <(find /proc/[0-9]*/fd -lname "/dev/video*" -printf "%h\n" 2> /dev/null | cut --delimiter=/ --fields=3 | sort --unique)
                  (IFS=$'\t' && echo "''${holders[*]}")
                }

                watch() {
                  inotifywait --quiet --monitor --event create --event delete --format changed --include 'video[0-9]+$' /dev &
                  if (($# > 0)); then
                    inotifywait --quiet --monitor --event open --event close --format used "$@" &
                  fi
                  wait
                }

                watcher=
                trap 'if [[ -n $watcher ]]; then pkill --parent "$watcher" || true; fi' EXIT
                trap 'exit 0' TERM INT HUP

                while true; do
                  cameras=(/dev/video*)
                  exec {events}< <(watch "''${cameras[@]}")
                  watcher=$!
                  report
                  event=
                  while read -r event <&"$events"; do
                    while read -r -t 0.3 later <&"$events"; do
                      if [[ $later == changed ]]; then
                        event=changed
                      fi
                    done
                    if [[ $event == changed ]]; then
                      break
                    fi
                    report
                  done
                  pkill --parent "$watcher" || true
                  exec {events}<&-
                  if [[ $event != changed ]]; then
                    exit 1
                  fi
                done
              '';
            })
            (writeShellApplication {
              name = "brightness-step";
              runtimeInputs = [
                brightnessctl
                ddcutil
              ];
              text = ''
                target=$1
                tenths=$2
                if [[ $target == backlight ]]; then
                  IFS=, read -r _ _ current _ max < <(brightnessctl --class=backlight --machine-readable info)
                else
                  read -r _ _ _ current max < <(ddcutil --bus "$target" --brief getvcp 10)
                fi
                level=$(((current * 10 + max / 2) / max + tenths))
                level=$((level < 0 ? 0 : level > 10 ? 10 : level))
                if [[ $target == backlight ]]; then
                  brightnessctl --class=backlight --quiet set $((level * max / 10))
                else
                  ddcutil --bus "$target" setvcp 10 $((level * max / 10))
                fi
                echo "$level"
              '';
            })
          ];

          home.file = {
            "Pictures/Wallpapers/higan.jpg".source = ./wallpapers/higan.jpg;
            "Pictures/Wallpapers/tsuki.png".source = ./wallpapers/tsuki.png;
          };

          programs.quickshell = {
            enable = true;
            configs.phos = phosShell;
            activeConfig = "phos";
            systemd.enable = true;
          };

          systemd.user.services.quickshell.Unit.PartOf = [ "graphical-session.target" ];
        };
    };
}
