_:
let
  graphicsAudioCard = "alsa_card.pci-0000_c1_00.1";
  laptopAudioCard = "alsa_card.pci-0000_c1_00.6";
  laptopMicrophoneCard = "alsa_card.pci-0000_c1_00.5-platform-acp-pdm-mach";
  laptopSpeakers = "alsa_output.pci-0000_c1_00.6.HiFi__Speaker__sink";
  laptopMicrophone = "alsa_input.pci-0000_c1_00.6.HiFi__Mic1__source";
  plusThreeDecibels = 1.4125;
  wirePlumberDefaultSinkVolume = 0.064;
  stereo = [
    "FL"
    "FR"
  ];
in
{
  den.aspects.phos.nixos =
    { pkgs, ... }:
    let
      # Measured by ed-2100 for the Framework 16 speakers; the repository has no license, so it is fetched, not vendored.
      speakerCorrection = pkgs.fetchurl {
        url = "https://raw.githubusercontent.com/ed-2100/fw-ee-profiles/8e231e37502b02337923fe2e4eaf08a3dec4093d/v1.0.0/Linux10-48k.wav";
        hash = "sha256-++/KBWv5ONmzLM4A+7p2tYN9hzsksNGAD71cOz5Rv8Q=";
      };
      correctionFor = channel: {
        type = "builtin";
        label = "convolver";
        name = "correction_${toString channel}";
        config = {
          filename = "${speakerCorrection}";
          inherit channel;
          gain = plusThreeDecibels;
        };
      };
      correctedSpeakers = (pkgs.formats.json { }).generate "laptop-speakers.json" {
        "node.description" = "Laptop speakers";
        "media.name" = "Laptop speakers";
        "filter.graph" = {
          nodes = [
            {
              type = "lv2";
              plugin = "http://lsp-plug.in/plugins/lv2/filter_stereo";
              name = "excursion";
              control = {
                ft = 1;
                fm = 2;
                s = 3;
                f = 100.0;
              };
            }
            (correctionFor 0)
            (correctionFor 1)
            {
              type = "lv2";
              plugin = "http://lsp-plug.in/plugins/lv2/limiter_stereo";
              name = "limiter";
              control = {
                lk = 7.0;
                at = 8.0;
                rt = 0.25;
                ovs = 2;
                dith = 8;
                alr = 0;
                boost = 0;
              };
            }
          ];
          links = [
            {
              output = "excursion:out_l";
              input = "correction_0:In";
            }
            {
              output = "excursion:out_r";
              input = "correction_1:In";
            }
            {
              output = "correction_0:Out";
              input = "limiter:in_l";
            }
            {
              output = "correction_1:Out";
              input = "limiter:in_r";
            }
          ];
          inputs = [
            "excursion:in_l"
            "excursion:in_r"
          ];
          outputs = [
            "limiter:out_l"
            "limiter:out_r"
          ];
        };
        "capture.props" = {
          "node.name" = "laptop_speakers";
          "node.nick" = "Laptop speakers";
          "media.class" = "Audio/Sink";
          "audio.position" = stereo;
          "device.api" = "dsp";
          "device.form_factor" = "internal";
          "state.default-volume" = wirePlumberDefaultSinkVolume;
          "priority.session" = 1000;
          "priority.driver" = 1000;
        };
        "playback.props" = {
          "node.name" = "laptop_speakers.output";
          "node.passive" = true;
          "target.object" = laptopSpeakers;
          "audio.position" = stereo;
        };
      };
    in
    {
      services.pipewire.wireplumber = {
        extraLv2Packages = [ pkgs.lsp-plugins ];
        extraConfig."50-sound-card" = {
          "wireplumber.profiles".main."node.software-dsp" = "required";

          "monitor.alsa.rules" = [
            # UCM keeps a sink for every HDMI port; ACP profiles follow the jacks, so only a connected monitor gets one.
            {
              matches = [ { "device.name" = graphicsAudioCard; } ];
              actions.update-props."api.alsa.use-ucm" = false;
            }
            # The raw speakers sit hidden behind the correction at full scale; the corrected sink carries the volume.
            {
              matches = [ { "device.name" = laptopAudioCard; } ];
              actions.update-props."device.routes.default-sink-volume" = 1.0;
            }
            # The microphone card is linked into the laptop card's UCM profile as Mic1, so ACP refuses to open it alone.
            {
              matches = [ { "device.name" = laptopMicrophoneCard; } ];
              actions.update-props."device.disabled" = true;
            }
            {
              matches = [ { "node.name" = laptopMicrophone; } ];
              actions.update-props = {
                "node.nick" = "Laptop microphone";
                "node.description" = "Laptop microphone";
              };
            }
          ];

          "node.software-dsp.rules" = [
            {
              matches = [ { "node.name" = laptopSpeakers; } ];
              actions.create-filter = {
                filter-path = "${correctedSpeakers}";
                hide-parent = true;
              };
            }
          ];
        };
      };
    };
}
