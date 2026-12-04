fail() {
  echo "install-phos: $*" >&2
  exit 1
}

step() {
  printf '\n== %s\n' "$*"
}

if [ "$(id -u)" -ne 0 ]; then
  exec sudo "$0" "$@"
fi

[ -d /sys/firmware/efi ] || fail "the installer was not started in UEFI mode"
[ -b "$BOOT_PARTITION" ] || fail "the Windows boot partition is missing, so this is not the expected disk"
[ -b "$WINDOWS_PARTITION" ] || fail "the Windows partition is missing, so this is not the expected disk"
for url in https://cache.nixos.org/nix-cache-info https://github.com; do
  curl --fail --silent --head --max-time 15 "$url" > /dev/null || fail "cannot reach $url; connect with nmtui first"
done

disk_name="$(lsblk --noheadings --output PKNAME "$BOOT_PARTITION")"
disk="/dev/$disk_name"
[ -b "$disk" ] || fail "cannot find the disk of the Windows boot partition"
[ "$(lsblk --noheadings --output PKNAME "$WINDOWS_PARTITION")" = "$disk_name" ] || fail "Windows and its boot partition are on different disks"

windows_partitions() {
  sfdisk --dump "$disk" | grep --ignore-case --fixed-strings --regexp="${BOOT_PARTITION##*/}" --regexp="${WINDOWS_PARTITION##*/}"
}

step "Secrets key"
secrets_key=/run/install-phos/sops-key.txt
if [ ! -s "$secrets_key" ]; then
  mkdir --parents /run/windows
  mount --types ntfs3 --options ro "$WINDOWS_PARTITION" /run/windows \
    || mount --types ntfs --options ro "$WINDOWS_PARTITION" /run/windows \
    || fail "cannot read the Windows partition"
  if [ -s "/run/windows/$SECRETS_KEY_PATH" ]; then
    install -D --mode=0600 "/run/windows/$SECRETS_KEY_PATH" "$secrets_key"
  fi
  umount /run/windows
fi
[ -s "$secrets_key" ] || fail "the secrets key is not at C:\\${SECRETS_KEY_PATH//\//\\} on Windows"
echo "copied from the Windows partition, which is unmounted again"

step "Partition"
if [ ! -b "$NIXOS_PARTITION" ]; then
  before="$(windows_partitions)"
  sector_size="$(blockdev --getss "$disk")"
  first_sector="$(sgdisk --first-in-largest "$disk" | tail --lines=1)"
  last_sector="$(sgdisk --end-of-largest "$disk" | tail --lines=1)"
  free_gibibytes=$(((last_sector - first_sector + 1) * sector_size / 1024 / 1024 / 1024))
  [ "$free_gibibytes" -ge 200 ] || fail "only $free_gibibytes GiB are unallocated on $disk"
  echo "creating a $free_gibibytes GiB partition named ${NIXOS_PARTITION##*/} in the unallocated space of $disk"
  sgdisk --new=0:0:0 --typecode=0:8300 --change-name="0:${NIXOS_PARTITION##*/}" "$disk"
  partprobe "$disk"
  udevadm settle
  [ "$(windows_partitions)" = "$before" ] || fail "the Windows partitions changed; stop here and check the disk"
  [ -b "$NIXOS_PARTITION" ] || fail "the new partition did not appear"
else
  echo "${NIXOS_PARTITION##*/} exists already"
fi
[ "$(lsblk --noheadings --output PKNAME "$NIXOS_PARTITION")" = "$disk_name" ] || fail "${NIXOS_PARTITION##*/} is on a different disk than Windows"

step "File systems"
"$FORMAT_AND_MOUNT"
mkdir --parents /mnt/boot
mountpoint --quiet /mnt/boot || mount --options umask=0077 "$BOOT_PARTITION" /mnt/boot
install -D --mode=0600 "$secrets_key" /mnt/var/lib/sops-nix/key.txt

step "System"
nixos-install --flake "$FLAKE" --no-root-passwd --no-channel-copy

step "Boot entry"
boot_loader='\EFI\systemd\systemd-bootx64.efi'
boot_partition_uuid="$(lsblk --noheadings --output PARTUUID "$BOOT_PARTITION")"
boot_entry="$(efibootmgr --verbose | grep --ignore-case --fixed-strings "$boot_partition_uuid" | grep --ignore-case --fixed-strings "$boot_loader" \
  | sed --quiet --regexp-extended 's/^Boot([0-9A-Fa-f]{4}).*/\1/p' | head --lines=1 || true)"
if [ -z "$boot_entry" ]; then
  efibootmgr --create --disk "$disk" --part "$(lsblk --noheadings --output PARTN "$BOOT_PARTITION")" \
    --label "Linux Boot Manager" --loader "$boot_loader"
else
  other_entries="$(efibootmgr | sed --quiet 's/^BootOrder: //p' | tr ',' '\n' | grep --invert-match --ignore-case --line-regexp "$boot_entry" | paste --serial --delimiters=, || true)"
  efibootmgr --bootnum "$boot_entry" --active
  efibootmgr --bootorder "$boot_entry${other_entries:+,$other_entries}"
fi

step "Done"
echo "Remove the stick and run: reboot"
echo "The first start creates the Secure Boot keys and restarts once by itself."
