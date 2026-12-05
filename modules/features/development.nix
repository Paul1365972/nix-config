_: {
  den.aspects.development = {
    nixos =
      { pkgs, ... }:
      {
        boot.binfmt.emulatedSystems = [ "aarch64-linux" ];
        # nix-ld lets VS Code Remote and rustup-downloaded toolchains run unmodified.
        programs.nix-ld.enable = true;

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
