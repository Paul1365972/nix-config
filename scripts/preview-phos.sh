#!/usr/bin/env bash
set -euo pipefail

usage="usage: preview-phos.sh start | run '<command in the desktop session>' | root '<command>' | shot <file.png> | stop"
repository=$(dirname "$(dirname "$(realpath "$0")")")
state=/tmp/phos-preview
store_port=5641

serial() {
  { printf '\nstty cols 240; %s\n' "$1"; sleep "${2:-5}"; } |
    $state/socat - "UNIX-CONNECT:$state/serial.sock" | sed 's/\x1b\[[0-9;?]*[a-zA-Z]//g; s/\r//g'
}

case "${1:-}" in
  start)
    mapfile -t built < <(nix build \
      "$repository#nixosConfigurations.phos.config.system.build.vm" \
      "$repository#nixosConfigurations.phos.pkgs.diod" \
      "$repository#nixosConfigurations.phos.pkgs.socat" \
      --no-link --print-out-paths)
    machine=${built[0]}
    diod=${built[1]}
    socat=${built[2]}
    "$0" stop
    mkdir -p "$state"
    ln -s "$socat/bin/socat" "$state/socat"
    setsid "$diod/sbin/diod" -f -n -H -S -U "$USER" \
      -e /nix/store -o ro -l "127.0.0.1:$store_port" -t 16 \
      > "$state/diod.log" 2>&1 &
    echo $! > "$state/diod.pid"
    QEMU_KERNEL_PARAMS="nix_store_9p=10.0.3.2:$store_port" \
      setsid "$machine/bin/run-phos-vm" -display none \
      -netdev "user,id=store,net=10.0.3.0/24,host=10.0.3.2" \
      -device "virtio-net-pci,netdev=store,mac=52:54:00:12:34:99" \
      -qmp "unix:$state/qmp.sock,server,nowait" \
      -serial "unix:$state/serial.sock,server,nowait" \
      > "$state/qemu.log" 2>&1 &
    for _ in {1..90}; do
      sleep 2
      pgrep -f "$state/qmp.sock" > /dev/null || break
      [[ $(serial 'pgrep -x quickshell > /dev/null && echo desktop-is-up' 2) == *$'\n'desktop-is-up* ]] && exit
    done
    cat "$state/qemu.log" >&2
    exit 1
    ;;
  run)
    session='XDG_RUNTIME_DIR=/run/user/1000 WAYLAND_DISPLAY=wayland-1 HYPRLAND_INSTANCE_SIGNATURE=$(ls /run/user/1000/hypr | head -1)'
    printf -v command '%q' "$2"
    serial "runuser -u paul -- env $session PATH=/etc/profiles/per-user/paul/bin:/run/current-system/sw/bin sh -c $command" "${3:-5}"
    ;;
  root) serial "$2" "${3:-5}" ;;
  shot)
    rm -f "$state/shot.png"
    { echo '{"execute":"qmp_capabilities"}'
      echo '{"execute":"screendump","arguments":{"filename":"'"$state/shot.png"'","format":"png"}}'
      sleep 2; } | "$state/socat" - "UNIX-CONNECT:$state/qmp.sock" > /dev/null
    cp "$state/shot.png" "$2"
    ;;
  stop)
    pkill -f "$state/qmp.sock" || true
    if [[ -f "$state/diod.pid" ]]; then
      kill "$(cat "$state/diod.pid")" 2>/dev/null || true
    fi
    pkill -f "diod.*127\.0\.0\.1:$store_port" || true
    rm -rf "$state"
    ;;
  *) echo "$usage" >&2; exit 1 ;;
esac
