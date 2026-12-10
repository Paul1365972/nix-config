{ den, ... }:
{
  den.aspects.darkness.provides.audio = {
    includes = [ den.aspects.audio ];

    nixos =
      { config, pkgs, ... }:
      let
        pinSoundCardMixer = pkgs.writeShellScript "pin-sound-card-mixer" ''
          ${pkgs.alsa-utils}/bin/amixer -q -c "$1" -s <<'EOF'
          cset name='Speaker Playback Switch' on
          cset name='Speaker Playback Volume' 197,197,197,197,197,197,197,197
          cset name='PCM Capture Source' 'Mic'
          cset name='PCM Capture Switch' on
          cset name='PCM Capture Volume' 4096,4096
          cset name='Mic Capture Switch' on
          cset name='Mic Capture Volume' 6928,6928
          cset name='Mic Playback Switch' off
          cset name='Line Playback Switch' off
          cset name='Line Capture Switch' off
          EOF
        '';
        upmix = {
          "channelmix.upmix" = true;
          "channelmix.upmix-method" = "simple";
        };
        gamecubeSound = pkgs.writers.writeJSON "gamecube-sound.conf" {
          "context.spa-libs" = {
            "audio.convert.*" = "audioconvert/libspa-audioconvert";
            "support.*" = "support/libspa-support";
          };
          "context.modules" = [
            {
              name = "libpipewire-module-rt";
              flags = [
                "ifexists"
                "nofail"
              ];
            }
            { name = "libpipewire-module-protocol-native"; }
            { name = "libpipewire-module-client-node"; }
            { name = "libpipewire-module-adapter"; }
            {
              name = "libpipewire-module-filter-chain";
              args = {
                "node.description" = "GameCube";
                "audio.channels" = 2;
                "audio.position" = [
                  "FL"
                  "FR"
                ];
                "filter.graph".nodes = [
                  {
                    type = "builtin";
                    label = "linear";
                    control.Mult = 0.35;
                  }
                ];
                "capture.props" = {
                  "node.name" = "gamecube.capture";
                  "target.object" = "alsa_input.usb-MACROSILICON_USB_Video-02.analog-stereo";
                  "state.restore-props" = false;
                };
                "playback.props" = {
                  "node.name" = "gamecube.playback";
                  "state.restore-props" = false;
                };
              };
            }
          ];
          "stream.properties" = upmix;
        };
      in
      {
        services.udev.extraRules = ''
          ACTION=="add|change", SUBSYSTEM=="sound", KERNEL=="controlC*", ENV{ID_VENDOR_ID}=="0d8c", ENV{ID_MODEL_ID}=="0102", RUN+="${pinSoundCardMixer} %n"
        '';

        systemd.user.services.gamecube-sound = {
          description = "GameCube sound";
          bindsTo = [ "gamecube.service" ];
          after = [ "gamecube.service" ];
          serviceConfig.ExecStart = "${config.services.pipewire.package}/bin/pipewire -c ${gamecubeSound}";
        };

        services.pipewire = {
          extraConfig = {
            client."20-upmix"."stream.properties" = upmix;
            pipewire-pulse."20-upmix"."stream.properties" = upmix;
          };

          wireplumber.extraConfig."50-sound-card" = {
            "wireplumber.settings" = {
              "device.restore-profile" = false;
            };

            "monitor.alsa.rules" = [
              {
                matches = [ { "device.name" = "~alsa_card\\.platform-.*\\.hdmi"; } ];
                actions.update-props."device.disabled" = true;
              }
              {
                matches = [ { "device.name" = "alsa_card.usb-0d8c_USB_Sound_Device-00"; } ];
                actions.update-props = {
                  "device.profile" = "output:analog-surround-40+input:analog-stereo";
                  "api.alsa.soft-mixer" = true;
                };
              }
              {
                matches = [
                  { "node.name" = "alsa_output.usb-0d8c_USB_Sound_Device-00.analog-surround-40"; }
                ];
                actions.update-props = upmix // {
                  "node.description" = "USB Audio 4.0";
                  "channelmix.normalize" = true;
                };
              }
            ];
          };
        };
      };
  };
}
