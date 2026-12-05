_: {
  den.aspects.phos = {
    nixos =
      { config, ... }:
      let
        owner = config.users.users.paul;
      in
      {
        users.users.paul.uid = 1000;

        fileSystems."/mnt/windows" = {
          device = "/dev/disk/by-uuid/2E1CFD591CFD1C91";
          fsType = "ntfs3";
          options = [
            "uid=${toString owner.uid}"
            "gid=${toString config.users.groups.${owner.group}.gid}"
            "windows_names"
            "umask=0077"
            "nofail"
            "x-gvfs-show"
            "x-gvfs-name=Windows"
          ];
        };
      };

    homeManager.systemd.user.tmpfiles.rules = [
      "L %h/Pictures/Wallpapers - - - - /mnt/windows/Users/paul/Pictures/Wallpapers"
    ];
  };
}
