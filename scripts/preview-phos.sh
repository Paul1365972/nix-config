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
    mapfile -t built < <(nix build \
      "$repository#nixosConfigurations.phos.config.system.build.vm" \
      "$repository#nixosConfigurations.phos.pkgs.nfs-utils^out" \
      "$repository#nixosConfigurations.phos.pkgs.kmod^out" \
      "$repository#nixosConfigurations.phos.pkgs.socat" \
      --no-link --print-out-paths)
    machine=${built[0]}
    nfs_utils=${built[1]}
    kmod=${built[2]}
    socat=${built[3]}
    "$0" stop
    mkdir -p "$state"
    ln -s "$socat/bin/socat" "$state/socat"
    ln -s "$nfs_utils" "$state/nfs-utils"
    sudo bash -c "
      set -eu
      $kmod/bin/modprobe nfsd
      mountpoint -q /proc/fs/nfsd || mount -t nfsd nfsd /proc/fs/nfsd
      mkdir -p /var/lib/nfs/v4recovery /etc/exports.d
      touch /etc/exports
      printf '/nix/store 127.0.0.1(ro,fsid=0,no_subtree_check,insecure,no_root_squash) 10.0.0.0/8(ro,fsid=0,no_subtree_check,insecure,no_root_squash) 172.16.0.0/12(ro,fsid=0,no_subtree_check,insecure,no_root_squash) 192.168.0.0/16(ro,fsid=0,no_subtree_check,insecure,no_root_squash)\n' > /etc/exports.d/phos-preview.exports
      $nfs_utils/bin/exportfs -ra
      pkill -x rpc.mountd 2>/dev/null || true
      setsid $nfs_utils/bin/rpc.mountd --no-nfs-version 3 </dev/null >/dev/null 2>&1
      $nfs_utils/bin/rpc.nfsd -N 3 -V 4.2 -U 16
    "
    QEMU_KERNEL_PARAMS="nix_store_nfs=10.0.3.2" \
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
    if [[ -L "$state/nfs-utils" ]]; then
      nfs_utils=$(readlink -f "$state/nfs-utils")
      sudo bash -c "
        $nfs_utils/bin/rpc.nfsd 0 2>/dev/null || true
        pkill -x rpc.mountd 2>/dev/null || true
        rm -f /etc/exports.d/phos-preview.exports
        $nfs_utils/bin/exportfs -ra 2>/dev/null || true
      " || true
    fi
    rm -rf "$state"
    ;;
  *) echo "$usage" >&2; exit 1 ;;
esac
