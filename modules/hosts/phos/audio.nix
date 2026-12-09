_:
let
  graphicsAudioCard = "alsa_card.pci-0000_c1_00.1";
  laptopSpeakers = "alsa_output.pci-0000_c1_00.6.HiFi__Speaker__sink";
  laptopMicrophone = "alsa_input.pci-0000_c1_00.6.HiFi__Mic1__source";
  rename = nodeName: label: {
    matches = [ { "node.name" = nodeName; } ];
    actions.update-props = {
      "node.nick" = label;
      "node.description" = label;
    };
  };
in
{
  den.aspects.phos.nixos.services.pipewire.wireplumber.extraConfig."50-sound-card"."monitor.alsa.rules" =
    [
      # UCM keeps a sink for every HDMI port; ACP profiles follow the jacks, so only a connected monitor gets one.
      {
        matches = [ { "device.name" = graphicsAudioCard; } ];
        actions.update-props."api.alsa.use-ucm" = false;
      }
      (rename laptopSpeakers "Laptop speakers")
      (rename laptopMicrophone "Laptop microphone")
    ];
}
