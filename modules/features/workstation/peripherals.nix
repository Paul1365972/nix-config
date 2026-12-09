_: {
  den.aspects.workstation.nixos =
    { pkgs, ... }:
    {
      services.udev.packages = [ pkgs.wooting-udev-rules ];
    };
}
