_: {
  den.aspects.shell =
    { host, ... }:
    let
      inherit ((builtins.head (builtins.attrValues host.users))) userName;
      wrapQuickshell =
        pkgs:
        pkgs.symlinkJoin {
          name = "quickshell-with-imageformats";
          paths = [
            # Quickshell 0.3.2 drops a Hyprland refresh requested while one is in flight, so a burst of events leaves windows stale; upstream main still does.
            # Quickshell 0.3.2 has no PipeWire clients, and native streams name their application only on their client.
            (pkgs.quickshell.overrideAttrs (previous: {
              patches = previous.patches or [ ] ++ [
                ./quickshell-rerun-mid-flight-refreshes.patch
                ./quickshell-node-client-properties.patch
              ];
            }))
          ];
          nativeBuildInputs = [ pkgs.makeBinaryWrapper ];
          postBuild = ''
            for binary in "$out"/bin/*; do
              wrapProgram "$binary" \
                --prefix QT_PLUGIN_PATH : "${pkgs.qt6.qtimageformats}/${pkgs.qt6.qtbase.qtPluginPrefix}"
            done
          '';
          meta.mainProgram = "quickshell";
        };
      buildShell =
        pkgs: source:
        pkgs.runCommand "phos-shell"
          {
            nativeBuildInputs = [ pkgs.qt6.qtshadertools ];
            passthru.fromSource = buildShell pkgs;
          }
          ''
            cp -r ${source} $out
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
          phosShell = buildShell pkgs ./phos;
          quickshell = wrapQuickshell pkgs;
        in
        {
          services.greetd = {
            enable = true;
            settings.default_session.command = lib.concatStringsSep " " [
              "env GREETER_USER=${userName} QT_SCALE_FACTOR=1.6 QT_WAYLAND_DISABLE_WINDOWDECORATION=1"
              "${lib.getExe pkgs.cage} -s --"
              "${lib.getExe quickshell} --path ${phosShell}/greeter.qml"
            ];
          };

          # Clearing VT1 keeps boot messages from flashing between the greeter and the session.
          systemd.services.greetd.serviceConfig = {
            TTYPath = "/dev/tty1";
            TTYVTDisallocate = true;
          };

          boot = {
            consoleLogLevel = 3;
            kernelParams = [
              "quiet"
              "udev.log_level=3"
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
        { lib, pkgs, ... }:
        let
          phosShell = buildShell pkgs ./phos;
          wallpaperThumbnails = pkgs.writeShellApplication {
            name = "phos-wallpaper-thumbs";
            runtimeInputs = with pkgs; [
              vips
              coreutils
            ];
            text = ''
              shopt -s nullglob nocaseglob
              wallpapers="$HOME/Pictures/Wallpapers"
              thumbnails="''${XDG_CACHE_HOME:-$HOME/.cache}/phos/wallpapers"
              mkdir --parents "$thumbnails"

              changed() {
                local link target
                link=$(stat --format %Y -- "$1")
                target=$(stat --dereference --format %Y -- "$1")
                echo $((link > target ? link : target))
              }

              partial=
              trap 'rm --force -- "$partial"' EXIT

              images=("$wallpapers"/*.{jpg,jpeg,png,webp,gif})
              if (( ''${#images[@]} > 128 )); then
                mapfile -d "" -t images < <(ls --zero -dt -- "''${images[@]}")
              fi
              declare -A keep=()
              for wallpaper in "''${images[@]:0:128}"; do
                thumbnail="$thumbnails/''${wallpaper##*/}.webp"
                keep["$thumbnail"]=1
                if [[ -e $thumbnail ]] && (($(stat --format %Y -- "$thumbnail") >= $(changed "$wallpaper"))); then
                  continue
                fi
                partial=$(mktemp "$thumbnails/.partial.XXXXXX.webp")
                if vips thumbnail "$wallpaper" "''${partial}[Q=82,keep=none]" 1440 --height 720 --size down; then
                  mv --force "$partial" "$thumbnail"
                else
                  rm --force -- "$partial"
                fi
                partial=
              done

              for thumbnail in "$thumbnails"/*.webp; do
                if [[ ! ''${keep[$thumbnail]+present} ]]; then
                  rm --force -- "$thumbnail"
                fi
              done
            '';
          };
        in
        {
          home.packages = with pkgs; [
            wallpaperThumbnails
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
            (writeShellApplication {
              name = "camera-watch";
              runtimeInputs = [
                inotify-tools
                util-linux
              ];
              text = ''
                shopt -s nullglob

                report() {
                  local cameras=(/dev/video*) descriptor camera process name names=()
                  local -A holders=()
                  for descriptor in /proc/[0-9]*/fd/*; do
                    for camera in "''${cameras[@]}"; do
                      if [[ $descriptor -ef $camera ]]; then
                        process=''${descriptor#/proc/}
                        holders[''${process%%/*}]=
                      fi
                    done
                  done
                  for process in "''${!holders[@]}"; do
                    if read -r name < "/proc/$process/comm"; then
                      names+=("$name")
                    fi
                  done
                  (IFS=$'\t' && echo "''${names[*]}")
                }

                exec {events}< <(exec setpriv --pdeathsig TERM inotifywait --monitor --event open --event close --include '/video[0-9]+$' --format used /dev 2>&1)
                watcher=$!
                while read -r event <&"$events"; do
                  if [[ $event != used ]]; then
                    echo "$event" >&2
                  fi
                  report
                done
                wait "$watcher"
              '';
            })
            (writeShellApplication {
              name = "phos-keymap";
              runtimeInputs = [
                jq
                libxkbcommon
              ];
              text = ''
                setting() {
                  hyprctl -j getoption "input:kb_$1" | jq --raw-output 'select(.str != "[[EMPTY]]").str'
                }

                file=$(setting file)
                if [[ -n $file ]]; then
                  exec xkbcli compile-keymap --keymap "$file"
                fi
                arguments=()
                for name in rules model layout variant options; do
                  value=$(setting "$name")
                  if [[ -n $value ]]; then
                    arguments+=("--$name" "$value")
                  fi
                done
                exec xkbcli compile-keymap "''${arguments[@]}"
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
            package = wrapQuickshell pkgs;
            configs.phos = phosShell;
            activeConfig = "phos";
            systemd.enable = true;
          };

          systemd.user.services.quickshell.Unit.PartOf = [ "graphical-session.target" ];

          systemd.user.tmpfiles.rules = [ "d %C/phos/wallpapers - - - -" ];

          systemd.user.paths.phos-wallpaper-thumbs = {
            Unit.Description = "Watch the wallpaper folder for thumbnails to refresh";
            Path = {
              PathChanged = "%h/Pictures/Wallpapers";
              MakeDirectory = true;
            };
            Install.WantedBy = [ "default.target" ];
          };

          systemd.user.services.phos-wallpaper-thumbs = {
            Unit.Description = "Refresh the wallpaper thumbnails";
            Service = {
              Type = "oneshot";
              ExecStart = lib.getExe wallpaperThumbnails;
              Nice = 15;
              IOSchedulingClass = "idle";
            };
            Install.WantedBy = [ "default.target" ];
          };
        };
    };
}
