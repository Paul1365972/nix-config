_: {
  den.aspects.workstation = {
    user.extraGroups = [ "wireshark" ];

    nixos =
      { pkgs, ... }:
      {
        programs.java = {
          enable = true;
          package = pkgs.jdk25;
        };
        programs.wireshark = {
          enable = true;
          package = pkgs.wireshark;
        };

        environment.systemPackages = with pkgs; [
          hcloud
          awscli2
          rclone
          restic
          jq
          libnotify
          nodejs
          poppler-utils
          tectonic
          openssl
          clang
          llvm
          cmake
          ninja
          gnumake
          pkg-config
          cargo-binstall
          kache
          binaryen
          wasm-bindgen-cli
          or-tools
          renderdoc
          tracy
          mitmproxy
          tigervnc
          rpi-imager
          qemu
          discordchatexporter-desktop
          vulkan-tools
          vulkan-caps-viewer
          smartmontools
          lm_sensors
          dust
          btop
        ];
      };

    homeManager.programs.gh = {
      enable = true;
      gitCredentialHelper.enable = true;
      settings.git_protocol = "https";
    };
  };
}
