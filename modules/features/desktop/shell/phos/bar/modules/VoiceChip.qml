pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components
import ".."

BarModule {
    id: root

    panelName: "voice"
    acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
    visible: Voice.inCall

    readonly property var topAvatars: (Voice.participants ?? []).slice(0, 3)
    readonly property color fgColor: highlighted ? Theme.accentText : Theme.barText
    readonly property color stateTint: Voice.deafened ? Theme.error : Voice.muted ? Theme.warning : Theme.accent

    implicitWidth: visible ? Math.min(220, row.implicitWidth + 18) : 0

    onClicked: mouse => {
        if (!interactive)
            return;
        if (mouse.button === Qt.MiddleButton) {
            Voice.toggleMute();
        } else if (mouse.button === Qt.RightButton) {
            Voice.toggleDeafen();
        } else {
            if (registerAnchor)
                registerAnchor("voice", root);
            Shell.toggle("voice", screen);
        }
    }

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 6

        Item {
            visible: root.topAvatars.length > 0
            implicitWidth: root.topAvatars.length > 0 ? 20 + (root.topAvatars.length - 1) * 12 : 0
            implicitHeight: 20

            Repeater {
                model: root.topAvatars

                Avatar {
                    required property var modelData
                    required property int index

                    x: index * 12
                    size: 20
                    source: modelData.avatar ?? ""
                    fallbackText: modelData.name ?? "?"
                    speaking: Boolean(modelData.speaking)
                    ringColor: Theme.accent
                }
            }
        }

        Txt {
            Layout.maximumWidth: 105
            text: Voice.channel || "Voice"
            font.pixelSize: Theme.fontSmall + 1
            font.weight: Font.DemiBold
            color: root.fgColor
        }

        Txt {
            visible: Voice.count > 0
            text: `${Voice.count}`
            font.pixelSize: Theme.fontSmall
            font.weight: Font.Bold
            color: root.highlighted ? Theme.accentText : Theme.barMuted
        }

        Icon {
            name: Voice.deafened ? "headset_off" : Voice.muted ? "mic_off" : "mic"
            size: 15
            color: root.highlighted ? Theme.accentText : root.stateTint
        }
    }
}
