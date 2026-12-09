_: {
  den.aspects.development = {
    nixos =
      { pkgs, ... }:
      {
        boot.binfmt.emulatedSystems = [ "aarch64-linux" ];
        # nix-ld lets VS Code Remote, rustup-downloaded toolchains and T3's headless Chrome run unmodified.
        programs.nix-ld = {
          enable = true;
          libraries = with pkgs; [
            alsa-lib
            at-spi2-core
            dbus
            expat
            glib
            libgbm
            libx11
            libxcb
            libxcomposite
            libxdamage
            libxext
            libxfixes
            libxkbcommon
            libxrandr
            nspr
            nss
          ];
        };

        environment.systemPackages = with pkgs; [
          nixd
          nixfmt
          nixfmt-tree
          rustup
          gcc
        ];
      };

    homeManager.programs.direnv = {
      enable = true;
      nix-direnv.enable = true;
    };
  };
}
