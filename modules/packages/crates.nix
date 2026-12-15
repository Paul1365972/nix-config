{ inputs, lib, ... }:
{
  flake-file.inputs.crane.url = "github:ipetkov/crane";

  perSystem =
    { pkgs, ... }:
    let
      craneLib = inputs.crane.mkLib pkgs;
      root = ../..;
      src = lib.fileset.toSource {
        inherit root;
        fileset = lib.fileset.unions [
          (root + "/Cargo.toml")
          (root + "/Cargo.lock")
          (root + "/crates")
        ];
      };
      package =
        name:
        let
          common = {
            inherit src;
            inherit (craneLib.crateNameFromCargoToml { cargoToml = root + "/crates/${name}/Cargo.toml"; })
              pname
              version
              ;
            strictDeps = true;
            cargoExtraArgs = "--locked --package ${name}";
            doCheck = false;
          };
        in
        craneLib.buildPackage (
          common
          // {
            cargoArtifacts = craneLib.buildDepsOnly common;
            meta.mainProgram = name;
          }
        );
    in
    {
      packages = lib.genAttrs (lib.attrNames (builtins.readDir (root + "/crates"))) package;
    };
}
