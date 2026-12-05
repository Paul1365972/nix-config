#!/usr/bin/env bash
set -euo pipefail

usage="usage: preview-phos.sh start | run '<command in the desktop session>' | root '<command>' | shot <file.png> | stop"
repository=$(dirname "$(dirname "$(realpath "$0")")")
state=/tmp/phos-preview
tool() { nix build --no-link --print-out-paths "$repository#nixosConfigurations.phos.pkgs.$1" | tail -1; }

serial() {
  { printf '\nstty cols 240; %s\n' "$1"; sleep "${2:-5}"; } |
    "$(tool socat)/bin/socat" - "UNIX-CONNECT:$state/serial.sock" | sed 's/\x1b\[[0-9;?]*[a-zA-Z]//g; s/\r//g'
}

case "${1:-}" in
  start)
    machine=$(nix build "$repository#nixosConfigurations.phos.config.system.build.vm" --no-link --print-out-paths)
    pkill -f "qemu-system.*-name phos" || true
    rm -rf $state && mkdir -p $state
    NIX_DISK_IMAGE=$state/disk.qcow2 setsid "$machine/bin/run-phos-vm" -display none       -device virtio-tablet-pci -device virtio-keyboard-pci       -qmp "unix:$state/qmp.sock,server,nowait" -serial "unix:$state/serial.sock,server,nowait"       > $state/qemu.log 2>&1 &
    sleep 5
    until [[ $(serial 'pgrep -x quickshell > /dev/null && echo desktop-is-up' 3) == *$'
'desktop-is-up* ]]; do sleep 5; done
    ;;
  run)
    session='XDG_RUNTIME_DIR=/run/user/1000 WAYLAND_DISPLAY=wayland-1 HYPRLAND_INSTANCE_SIGNATURE=$(ls /run/user/1000/hypr | head -1)'
    serial "runuser -u paul -- env $session PATH=/etc/profiles/per-user/paul/bin:/run/current-system/sw/bin sh -c '$2'" "${3:-5}"
    ;;
  root) serial "$2" "${3:-5}" ;;
  shot)
    { echo '{"execute":"qmp_capabilities"}'
      echo '{"execute":"screendump","arguments":{"filename":"'$state/shot.png'","format":"png"}}'
      sleep 2; } | "$(tool socat)/bin/socat" - "UNIX-CONNECT:$state/qmp.sock" > /dev/null
    cp $state/shot.png "$2"
    ;;
  stop)
    pkill -f "qemu-system.*-name phos" || true
    rm -rf $state
    ;;
  *) echo "$usage" >&2; exit 1 ;;
esac
