_: {
  den.aspects.phos.nixos = {
    boot.supportedFilesystems.ntfs = true;

    # The kernel's ntfs3 driver refuses the USB backup drive with a bare ENOENT, while ntfs-3g mounts it.
    services.udisks2.settings."mount_options.conf"."/dev/disk/by-uuid/3A7E83B57E836909".ntfs_drivers =
      "ntfs";
  };
}
