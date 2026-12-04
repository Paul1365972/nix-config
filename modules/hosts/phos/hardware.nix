{ inputs, ... }:
{
  flake-file.inputs.nixos-hardware.url = "github:NixOS/nixos-hardware";

  den.aspects.phos.nixos = {
    imports = [ inputs.nixos-hardware.nixosModules.framework-16-amd-ai-300-series ];

    hardware.enableRedistributableFirmware = true;
    services.fwupd.enable = true;
  };
}
