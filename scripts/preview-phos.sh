#!/usr/bin/env bash
set -euo pipefail

usage="usage: preview-phos.sh start | run '<command in the desktop session>' | root '<command>' | shot <file.png> | stop"
repository=$(dirname "$(dirname "$(realpath "$0")")")
state=/tmp/phos-preview

serial() {
  { printf '\nstty cols 240; %s\n' "$1"; sleep "${2:-5}"; } |
    $state/socat - "UNIX-CONNECT:$state/serial.sock" | sed 's/\x1b\[[0-9;?]*[a-zA-Z]//g; s/\r//g'
}

case "${1:-}" in
  start)
    machine=$(nix build "$repository#nixosConfigurations.phos.config.system.build.vm" --no-link --print-out-paths)
    "$0" stop
    mkdir -p $state
    ln -s "$(nix build "$repository#nixosConfigurations.phos.pkgs.socat" --no-link --print-out-paths)/bin/socat" $state/socat
    NIX_DISK_IMAGE=$state/disk.qcow2 setsid "$machine/bin/run-phos-vm" -display none -vnc 127.0.0.1:1 \
      -qmp "unix:$state/qmp.sock,server,nowait" -serial "unix:$state/serial.sock,server,nowait" \
      > $state/qemu.log 2>&1 &
    for _ in {1..90}; do
      sleep 5
      pgrep -f "$state/qmp.sock" > /dev/null || break
      [[ $(serial 'pgrep -x quickshell > /dev/null && echo desktop-is-up' 3) == *$'\n'desktop-is-up* ]] && exit
    done
    cat $state/qemu.log >&2
    exit 1
    ;;
  run)
    session='XDG_RUNTIME_DIR=/run/user/1000 WAYLAND_DISPLAY=wayland-1 HYPRLAND_INSTANCE_SIGNATURE=$(ls /run/user/1000/hypr | head -1)'
    printf -v command '%q' "$2"
    serial "runuser -u paul -- env $session PATH=/etc/profiles/per-user/paul/bin:/run/current-system/sw/bin sh -c $command" "${3:-5}"
    ;;
  root) serial "$2" "${3:-5}" ;;
  shot)
    rm -f $state/shot.png
    { echo '{"execute":"qmp_capabilities"}'
      echo '{"execute":"screendump","arguments":{"filename":"'$state/shot.png'","format":"png"}}'
      sleep 2; } | $state/socat - "UNIX-CONNECT:$state/qmp.sock" > /dev/null
    cp $state/shot.png "$2"
    ;;
  stop)
    pkill -f "$state/qmp.sock" || true
    rm -rf $state
    ;;
  *) echo "$usage" >&2; exit 1 ;;
esac
