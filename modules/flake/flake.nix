{ den, inputs, ... }:
{
  flake-file.inputs = {
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # nixos-* channels gate on the NixOS test jobset, so their revisions are fully built on
    # cache.nixos.org; nixpkgs-unstable runs ahead of it and lands uncached paths.
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  imports = [
    (inputs.flake-file.flakeModules.dendritic or { })
    (inputs.den.flakeModules.dendritic or { })
    (inputs.treefmt-nix.flakeModule or { })
  ];

  den.default = {
    nixos.system.stateVersion = "26.05";
    homeManager.home.stateVersion = "26.05";
    includes = [
      den.batteries.define-user
      den.batteries.hostname
    ];
  };

  den.schema.user.classes = [
    "user"
    "homeManager"
  ];

  perSystem.treefmt = {
    projectRootFile = "flake.nix";
    settings.formatter = {
      deadnix.priority = 1;
      statix.priority = 2;
      nixfmt.priority = 3;
    };
    programs = {
      deadnix.enable = true;
      statix.enable = true;
      nixfmt.enable = true;
      rustfmt = {
        enable = true;
        edition = "2024";
      };
    };
  };
}
