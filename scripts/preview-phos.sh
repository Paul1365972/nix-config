#!/usr/bin/env bash
set -euo pipefail

usage="usage: preview-phos.sh start | run '<command in the desktop session>' | root '<command>' | shot <file.png> | stop"
repository=$(dirname "$(dirname "$(realpath "$0")")")
state=/tmp/phos-preview

backdoor() {
  local marker="preview-$$-$RANDOM" line
  coproc console { exec "$state/socat" - "UNIX-CONNECT:$state/backdoor.sock"; }
  printf 'echo %s-started; (eval %q) < /dev/null 2>&1; echo "%s-finished $?"\n' "$marker" "$1" "$marker" >&"${console[1]}"
  while IFS= read -r line <&"${console[0]}" && [[ $line != "$marker-started" ]]; do :; done
  while IFS= read -r line <&"${console[0]}"; do
    if [[ $line =~ ^$marker-finished\ ([0-9]+)$ ]]; then
      return "${BASH_REMATCH[1]}"
    fi
    printf '%s\n' "$line"
  done
  echo "the preview machine closed its console before the command finished" >&2
  return 1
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
      pkill -x rpc.mountd || (( \$? == 1 ))
      setsid $nfs_utils/bin/rpc.mountd --no-nfs-version 3 </dev/null >/dev/null 2>&1
      $nfs_utils/bin/rpc.nfsd -N 3 -V 4.2 -U 16
    "
    exec {announcements}< <(
      QEMU_KERNEL_PARAMS="nix_store_nfs=10.0.3.2" exec setsid "$machine/bin/run-phos-vm" -display none \
        -netdev "user,id=store,net=10.0.3.0/24,host=10.0.3.2" \
        -device "virtio-net-pci,netdev=store,mac=52:54:00:12:34:99" \
        -qmp "unix:$state/qmp.sock,server,nowait" \
        -serial "unix:$state/serial.sock,server,nowait" \
        -chardev stdio,id=announcements,signal=off -serial chardev:announcements \
        -device virtio-serial-pci -chardev "socket,id=backdoor,path=$state/backdoor.sock,server=on,wait=off" -device virtconsole,chardev=backdoor \
        < /dev/null 2> "$state/qemu.log"
    )
    while read -r announcement <&"$announcements"; do
      if [[ $announcement == desktop-is-up* ]]; then exit; fi
    done
    cat "$state/qemu.log" >&2
    exit 1
    ;;
  run) backdoor "systemd-run --machine=paul@ --user --pipe --wait --quiet -- /bin/sh -c $(printf '%q' "$2")" ;;
  root) backdoor "$2" ;;
  shot)
    rm -f "$state/shot.png"
    coproc monitor { exec "$state/socat" - "UNIX-CONNECT:$state/qmp.sock"; }
    printf '%s\n' '{"execute":"qmp_capabilities"}' \
      '{"execute":"screendump","arguments":{"filename":"'"$state/shot.png"'","format":"png"},"id":"shot"}' >&"${monitor[1]}"
    reply=
    while read -r reply <&"${monitor[0]}" && ! [[ $reply =~ \"id\":\ *\"shot\" ]]; do :; done
    if ! [[ $reply =~ \"id\":\ *\"shot\" ]]; then
      echo "the preview machine closed its monitor before the screenshot" >&2
      exit 1
    fi
    if [[ $reply != *'"return"'* ]]; then
      echo "$reply" >&2
      exit 1
    fi
    cp "$state/shot.png" "$2"
    ;;
  stop)
    pkill -f "$state/qmp.sock" || (($? == 1))
    if [[ -L "$state/nfs-utils" ]]; then
      nfs_utils=$(readlink -f "$state/nfs-utils")
      sudo bash -c "
        set -eu
        if mountpoint -q /proc/fs/nfsd; then $nfs_utils/bin/rpc.nfsd 0; fi
        pkill -x rpc.mountd || (( \$? == 1 ))
        rm -f /etc/exports.d/phos-preview.exports
        $nfs_utils/bin/exportfs -ra
      "
    fi
    rm -rf "$state"
    ;;
  *) echo "$usage" >&2; exit 1 ;;
esac
