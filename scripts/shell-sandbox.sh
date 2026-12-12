#!/usr/bin/env bash
set -euo pipefail

usage="usage: shell-sandbox.sh start software|sway|hyprland | review <box> [reference] | shell <box> | run <box> <command>... | ipc <box> <target> <function> [argument]... | shot <box> <name> [output] | log <box> | stop <box>"
script=$(realpath "$0")
repository=$(dirname "$(dirname "$script")")
configuration="$repository#nixosConfigurations.phos"
runtime=/run/user/$(id -u)
passed_variables=(
  LANG LANGUAGE LOCALE_ARCHIVE TZDIR USER LOGNAME SHELL TERMINFO_DIRS NIX_PROFILES
  XDG_DATA_DIRS XDG_CONFIG_DIRS QML2_IMPORT_PATH NIXPKGS_QT6_QML_IMPORT_PATH QT_PLUGIN_PATH QT_QPA_PLATFORMTHEME
  GTK_PATH GTK2_RC_FILES GTK_A11Y GIO_EXTRA_MODULES XCURSOR_PATH XCURSOR_THEME XCURSOR_SIZE
  HYPRCURSOR_THEME HYPRCURSOR_SIZE NIXOS_OZONE_WL NO_AT_BRIDGE FC_FONTATIONS
)

fail() {
  echo "$*" >&2
  exit 1
}

declare -A tool
load_tools() {
  local name path
  while IFS=$'\t' read -r name path; do
    tool[$name]=$path
  done < "$box/tools"
}

start() {
  local mode=${1:-} desktop name environment mounts node channel line
  local names=(bubblewrap dbus grim wtype quickshell) installables=(
    "$configuration.pkgs.bubblewrap^out"
    "$configuration.pkgs.dbus^out"
    "$configuration.pkgs.grim^out"
    "$configuration.pkgs.wtype^out"
    "$configuration.config.home-manager.users.$USER.programs.quickshell.package"
  )
  case $mode in
    software | sway)
      desktop=sway names+=(sway) installables+=("$configuration.pkgs.sway^out")
      ;;
    hyprland)
      desktop=Hyprland names+=(socat labwc hyprland)
      installables+=(
        "$configuration.pkgs.socat^out"
        "$configuration.pkgs.labwc^out"
        "$configuration.config.programs.hyprland.package^out"
      )
      ;;
    *) fail "$usage" ;;
  esac
  local paths built fonts
  if [[ $mode == software ]]; then
    names+=(libnotify dconf)
    installables+=("$configuration.pkgs.libnotify^out" "$configuration.pkgs.dconf^out")
    fonts=$(nix build --impure --no-link --print-out-paths --expr "
      let pkgs = (builtins.getFlake \"$repository\").nixosConfigurations.phos.pkgs;
      in pkgs.makeFontsConf {
        fontDirectories = with pkgs; [ inter nunito departure-mono material-symbols nerd-fonts.jetbrains-mono ];
      }")
  fi
  paths=$(nix build --no-link --print-out-paths "${installables[@]}")
  mapfile -t built <<< "$paths"
  ((${#built[@]} == ${#names[@]})) || fail "unexpected build outputs"

  box=$(mktemp --directory --tmpdir shell-sandbox.XXXXXX)
  mkdir -p "$box/home" "$box/greeter" "$box/shots"
  paste <(printf "%s\n" "${names[@]}") <(printf "%s\n" "${built[@]}") > "$box/tools"
  load_tools

  if [[ $mode == software ]]; then
    mkdir -p "$box/home/Pictures"
    cp -R "$repository/modules/features/desktop/shell/wallpapers" "$box/home/Pictures/Wallpapers"
  fi
  {
    if [[ $mode == software ]]; then
      printf '%s\n' "WLR_RENDERER=pixman" "LIBGL_ALWAYS_SOFTWARE=1" "FONTCONFIG_FILE=$fonts"
    fi
    for name in "${passed_variables[@]}" $(compgen -e LC_); do
      if [[ -v $name ]]; then printf '%s=%s\n' "$name" "${!name}"; fi
    done
    printf "PATH=%s\n" "$(printf "%s/bin:" "${tool[@]}")$PATH"
    printf '%s\n' \
      "HOME=$box/home" \
      "XDG_CONFIG_HOME=$box/home/.config" \
      "XDG_CACHE_HOME=$box/home/.cache" \
      "XDG_DATA_HOME=$box/home/.local/share" \
      "XDG_STATE_HOME=$box/home/.local/state" \
      "XDG_RUNTIME_DIR=$runtime" \
      "DBUS_SESSION_BUS_ADDRESS=unix:path=$runtime/bus" \
      "XDG_SESSION_TYPE=wayland" \
      "XDG_CURRENT_DESKTOP=$desktop" \
      "QT_QPA_PLATFORM=wayland" \
      "LIBSEAT_BACKEND=noop"
  } > "$box/environment"
  mapfile -t environment < "$box/environment"

  case $mode in
    software | sway)
      cat > "$box/sway.conf" <<EOF
xwayland disable
output HEADLESS-1 mode --custom 2560x1600@60Hz scale 1.6
exec $script announce $box session
EOF
      ;;
    hyprland)
      cat > "$box/hyprland.lua" <<EOF
hl.monitor({ output = "eDP-1", mode = "2560x1600@60", position = "0x0", scale = 1.6 })
hl.monitor({ output = "DP-1", mode = "2560x1440@60", position = "1600x0", scale = 1.25 })
hl.config({
  xwayland = { enabled = false },
  misc = { disable_hyprland_logo = true, disable_splash_rendering = true, disable_watchdog_warning = true, force_default_wallpaper = 0 },
  ecosystem = { no_update_news = true, no_donation_nag = true },
})
hl.on("hyprland.start", function() hl.exec_cmd("$script announce $box session") end)
local sized = false
hl.on("monitor.layout_changed", function()
  local laptop = hl.get_monitor("eDP-1")
  if not sized and laptop and laptop.width == 2560 and laptop.height == 1600 then
    sized = true
    hl.exec_cmd("$script announce $box session")
  end
end)
EOF
      mkdir "$box/labwc"
      cat > "$box/labwc/rc.xml" <<EOF
<labwc_config>
  <windowRules>
    <windowRule identifier="aquamarine" title="aquamarine - eDP-1"><action name="ResizeTo" width="2560" height="1600" /></windowRule>
    <windowRule identifier="aquamarine" title="aquamarine - DP-1"><action name="ResizeTo" width="2560" height="1440" /></windowRule>
  </windowRules>
</labwc_config>
EOF
      ;;
  esac

  mounts=(
    --proc /proc
    --tmpfs /tmp --bind "$box" "$box"
    --perms 0700 --tmpfs "$runtime"
  )
  if [[ $mode == software ]]; then
    mounts=(--ro-bind / / "${mounts[@]}" --dev /dev --tmpfs /var/lib --tmpfs /run/dbus)
  else
    mounts=(--dev-bind / / "${mounts[@]}" --tmpfs /dev/input --tmpfs /dev/dri)
    for node in /dev/dri/renderD*; do
      if [[ -c $node ]]; then mounts+=(--dev-bind "$node" "$node"); fi
    done
  fi
  mounts+=(--bind "$box/greeter" /var/lib/phos-greeter)
  if [[ $mode != software && -d $HOME/Pictures/Wallpapers ]]; then
    mkdir -p "$box/home/Pictures/Wallpapers"
    mounts+=(--ro-bind "$HOME/Pictures/Wallpapers" "$box/home/Pictures/Wallpapers")
  fi

  exec {channel}< <(exec setsid flock --exclusive --no-fork "$box/sandbox.lock" env -i "${environment[@]}" \
    "${tool[bubblewrap]}/bin/bwrap" "${mounts[@]}" --unshare-user --unshare-pid --info-fd 3 -- "$script" inside "$box" "$mode" \
    3>&1 2>>"$box/sandbox.log" < /dev/null)
  while read -r line <&"$channel"; do
    if [[ $line =~ \"child-pid\":\ ([0-9]+) ]]; then echo "${BASH_REMATCH[1]}" > "$box/sandbox.pid"; fi
    if [[ $line =~ \"pid-namespace\":\ ([0-9]+) ]]; then echo "${BASH_REMATCH[1]}" > "$box/sandbox.namespace"; fi
    if [[ $line == "}" ]]; then break; fi
  done
  [[ -f $box/sandbox.pid && -f $box/sandbox.namespace ]] || fail "bubblewrap did not start, see $box/sandbox.log"
  sandbox=$(< "$box/sandbox.pid")
  if read -r line <&"$channel" && [[ $line == ready ]]; then
    exec {channel}<&-
    echo "$box"
  else
    exec {channel}<&-
    stop > /dev/null
    fail "the $mode session did not start, see the logs in $box"
  fi
}

inside() {
  box=$1
  local mode=$2 bus host_display
  load_tools
  exec 3>&1 >> "$box/sandbox.log" 2>&1
  if [[ $mode == software ]]; then
    export XDG_DATA_DIRS="${tool[dconf]}/share:${XDG_DATA_DIRS:-/usr/share}"
  fi
  exec {bus}< <(exec "${tool[dbus]}/bin/dbus-daemon" --session --nofork --address="$DBUS_SESSION_BUS_ADDRESS" --print-address)
  read -r _ <&"$bus" || fail "the session bus did not start"
  exec {bus}<&-
  case $mode in
    software | sway)
      launch session env WLR_BACKENDS=headless WLR_LIBINPUT_NO_DEVICES=1 "${tool[sway]}/bin/sway" --config "$box/sway.conf"
      ;;
    hyprland)
      launch host env WLR_BACKENDS=headless WLR_LIBINPUT_NO_DEVICES=1 "${tool[labwc]}/bin/labwc" --config-dir "$box/labwc" --startup "$script announce $box host"
      host_display=$(sed -n 's/^WAYLAND_DISPLAY=//p' "$box/host.env")
      [[ -n $host_display && -S $XDG_RUNTIME_DIR/$host_display ]] || fail "refusing to start Hyprland without a nested Wayland display"
      launch session env WAYLAND_DISPLAY="$host_display" "${tool[hyprland]}/bin/Hyprland" --config "$box/hyprland.lua"
      hyprctl output create wayland eDP-1
      hyprctl output remove WAYLAND-1
      read -r _ < "$XDG_RUNTIME_DIR/session.ready" || fail "Hyprland exited before eDP-1 took its size, see $box/session.log"
      attach_keyboard "starting data transfer loop" "activelayout>>hl-virtual-keyboard-wtype" \
        "${tool[socat]}/bin/socat" -d -d -u "UNIX-CONNECT:$XDG_RUNTIME_DIR/hypr/$(session_variable HYPRLAND_INSTANCE_SIGNATURE)/.socket2.sock" STDOUT
      ;;
  esac
  echo ready >&3
  exec 3>&-
  wait "$session"
}

session_variable() {
  sed -n "s/^$1=//p" "$box/session.env"
}

attach_keyboard() {
  local subscribed=$1 added=$2 events subscription keyboard watcher finished line=
  shift 2
  exec {events}< <(exec "$@" 2>&1)
  subscription=$!
  while [[ $line != *"$subscribed"* ]] && read -r line <&"$events"; do :; done
  [[ $line == *"$subscribed"* ]] || fail "could not subscribe to input events with $1"
  mkfifo "$XDG_RUNTIME_DIR/keyboard"
  WAYLAND_DISPLAY=$(session_variable WAYLAND_DISPLAY) "${tool[wtype]}/bin/wtype" - <> "$XDG_RUNTIME_DIR/keyboard" >> "$box/keyboard.log" 2>&1 &
  keyboard=$!
  await_line "$added" <&"$events" &
  watcher=$!
  wait -n -p finished "$keyboard" "$watcher" || fail "the keyboard did not appear, see $box/keyboard.log"
  [[ $finished == "$watcher" ]] || fail "the keyboard exited, see $box/keyboard.log"
  kill "$subscription"
  exec {events}<&-
}

await_line() {
  local line
  while read -r line; do
    if [[ $line == *"$1"* ]]; then return 0; fi
  done
  return 1
}

hyprctl() {
  local answer
  answer=$(HYPRLAND_INSTANCE_SIGNATURE=$(session_variable HYPRLAND_INSTANCE_SIGNATURE) "${tool[hyprland]}/bin/hyprctl" "$@")
  [[ $answer == ok ]] || fail "hyprctl $*: $answer"
}

launch() {
  local name=$1
  shift
  mkfifo "$XDG_RUNTIME_DIR/$name.ready"
  "$@" 4<> "$XDG_RUNTIME_DIR/$name.ready" >> "$box/$name.log" 2>&1 &
  session=$!
  read -r _ < "$XDG_RUNTIME_DIR/$name.ready" || fail "$name exited before it was ready, see $box/$name.log"
}

announce() {
  local box=$1 name=$2
  printf '%s\n' "WAYLAND_DISPLAY=$WAYLAND_DISPLAY" \
    ${SWAYSOCK:+"SWAYSOCK=$SWAYSOCK"} \
    ${HYPRLAND_INSTANCE_SIGNATURE:+"HYPRLAND_INSTANCE_SIGNATURE=$HYPRLAND_INSTANCE_SIGNATURE"} > "$box/$name.env"
  echo ready > "$XDG_RUNTIME_DIR/$name.ready"
}

open_box() {
  [[ -f ${1:-}/sandbox.pid ]] || fail "$usage"
  box=$(realpath "$1")
  load_tools
  sandbox=$(< "$box/sandbox.pid")
}

running() {
  [[ $(readlink "/proc/$sandbox/ns/pid") == "pid:[$(< "$box/sandbox.namespace")]" ]]
}

enter() {
  local environment
  running || fail "the sandbox in $box is not running"
  mapfile -t environment < <(cat "$box/environment" "$box/session.env")
  nsenter --target "$sandbox" --user --mount --pid --preserve-credentials --wd="$PWD" -- env -i "${environment[@]}" "$@"
}

build_shell() {
  local source=$repository/modules/features/desktop/shell/phos untracked
  [[ -f $box/shell.path ]] && fail "a shell already runs in $box"
  untracked=$(git -C "$repository" ls-files --others --exclude-standard -- "$source")
  [[ -z $untracked ]] || printf 'These untracked files run here, but a deploy leaves them out until they are git added:\n%s\n' "$untracked" >&2
  phos=$(nix build --impure --no-link --print-out-paths --expr "
    (builtins.getFlake \"$repository\").nixosConfigurations.phos.config.home-manager.users.$USER.programs.quickshell.configs.phos.fromSource
      (builtins.path { path = /. + \"$source\"; name = \"phos\"; })")
}

shell() {
  local phos
  build_shell
  enter "${tool[quickshell]}/bin/qs" --daemonize --path "$phos/shell.qml"
  [[ $(enter "${tool[quickshell]}/bin/qs" list --json --path "$phos/shell.qml") == "["* ]] || fail "the shell exited while loading; read why with: shell-sandbox.sh log $box"
  echo "$phos" > "$box/shell.path"
}

review() {
  local phos directory preset magick reference=${1:-} changed=0
  if [[ -n $reference ]]; then
    magick=$(nix build --no-link --print-out-paths "$configuration.pkgs.imagemagick^out")/bin/magick
  fi
  build_shell
  directory=$(mktemp -d "$box/review.XXXXXX")
  cp -rs "$phos"/. "$directory/"
  cp "$repository/scripts/Review.qml" "$directory/"
  enter env PHOS_REVIEW="$directory" "${tool[quickshell]}/bin/qs" --path "$directory/Review.qml"
  for preset in studio higan sekaipop tsuki; do
    [[ -s $directory/$preset.png ]] || fail "missing capture for $preset"
    if [[ -n $reference ]] && ! "$magick" compare -metric AE -fuzz 2% "$reference/$preset.png" "$directory/$preset.png" "$directory/$preset-diff.png" 2>"$directory/$preset-metric.txt"; then
      echo "different rendering for $preset, see $directory/$preset-metric.txt" >&2
      changed=1
    fi
  done
  echo "$directory"
  return "$changed"
}

run() {
  enter "$@"
}

ipc() {
  [[ -f $box/shell.path ]] || fail "no shell runs in $box"
  enter "${tool[quickshell]}/bin/qs" ipc --path "$(< "$box/shell.path")/shell.qml" call "$@"
}

log() {
  [[ -f $box/shell.path ]] || fail "no shell runs in $box"
  enter "${tool[quickshell]}/bin/qs" log --path "$(< "$box/shell.path")/shell.qml" "$@"
}

shot() {
  local name=${1:?$usage} output=${2:-}
  enter "${tool[grim]}/bin/grim" ${output:+-o "$output"} "$box/shots/$name.png"
  echo "$box/shots/$name.png"
}

stop() {
  local namespace process
  if running; then
    exec {namespace}< "/proc/$sandbox/ns/pid"
    kill -KILL "$sandbox"
    pidwait -F "$box/sandbox.pid" || ! running
  fi
  flock --exclusive "$box/sandbox.lock" true
  if [[ -v namespace ]]; then
    for process in /proc/[0-9]*; do
      if [[ $(readlink "$process/ns/pid") == "$(readlink "/proc/self/fd/$namespace")" ]]; then fail "process ${process#/proc/} outlived the sandbox in $box"; fi
    done
    exec {namespace}<&-
  fi
  echo "$box"
}

case ${1:-} in
  start) start "${2:-}" ;;
  inside | announce) "$@" ;;
  shell | review | run | ipc | log | shot | stop)
    open_box "${2:-}"
    "$1" "${@:3}"
    ;;
  *) fail "$usage" ;;
esac
