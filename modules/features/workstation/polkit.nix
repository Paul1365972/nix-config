_: {
  den.aspects.workstation.nixos.security.polkit.extraConfig = ''
    polkit.addRule(function (action, subject) {
      if (action.id === "org.freedesktop.udisks2.filesystem-mount-system" && subject.isInGroup("wheel") && subject.local && subject.active) {
        return polkit.Result.YES;
      }
    });
  '';
}
