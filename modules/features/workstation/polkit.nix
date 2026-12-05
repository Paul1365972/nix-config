_: {
  den.aspects.workstation.nixos =
    { pkgs, ... }:
    {
      systemd.services.passwordless-root = {
        description = "Root without a password for the desktop user";
        serviceConfig = {
          ExecStart = "${pkgs.coreutils}/bin/sleep 4h";
          RuntimeDirectory = "passwordless-root";
        };
      };

      security.polkit.extraConfig = ''
        polkit.addRule(function (action, subject) {
          if (!subject.isInGroup("wheel") || !subject.local || !subject.active) {
            return;
          }
          if (action.id === "org.freedesktop.udisks2.filesystem-mount-system") {
            return polkit.Result.YES;
          }
          if (action.id === "org.freedesktop.systemd1.manage-units") {
            try {
              polkit.spawn(["${pkgs.coreutils}/bin/test", "-d", "/run/passwordless-root"]);
              return polkit.Result.YES;
            } catch (error) {}
          }
        });
      '';
    };
}
