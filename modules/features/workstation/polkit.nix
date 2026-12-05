_: {
  den.aspects.workstation.nixos.security.polkit.extraConfig = ''
    polkit.addRule(function (action, subject) {
      const passwordless = [
        "org.freedesktop.systemd1.manage-units",
        "org.freedesktop.udisks2.filesystem-mount-system",
      ];
      if (subject.isInGroup("wheel") && subject.local && subject.active && passwordless.indexOf(action.id) >= 0) {
        return polkit.Result.YES;
      }
    });
  '';
}
