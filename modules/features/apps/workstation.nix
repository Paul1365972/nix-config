{ inputs, ... }:
{
  den.aspects.workstation-applications.nixos = { pkgs, ... }: {
    programs.gnome-disks.enable = true;
    programs.seahorse.enable = true;
    environment.systemPackages = with pkgs; [
      (google-chrome.override { commandLineArgs = "--password-store=gnome-libsecret"; })
      (vscode.override { commandLineArgs = "--password-store=gnome-libsecret"; })
      inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.t3code
      chatgpt
      firefox
      vesktop
      protonmail-desktop
      proton-pass
      proton-pass-cli
      proton-vpn
      gnome-calculator
      snapshot
    ];
  };
}
