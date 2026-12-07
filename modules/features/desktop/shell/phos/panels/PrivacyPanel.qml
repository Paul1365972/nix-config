pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components

Popout {
    id: root

    name: "privacy"
    cardWidth: 360

    Plate {
        id: plate
        visible: Privacy.active
        width: parent.width
        title: "In use"
        subtitle: Privacy.streams.length === 1 ? "1 stream" : `${Privacy.streams.length} streams`

        Txt {
            Layout.fillWidth: true
            text: Privacy.summary
            color: plate.ink
            font.pixelSize: Theme.fontTitle + 1
            font.weight: Font.Bold
        }
    }

    Column {
        visible: Privacy.active
        width: parent.width
        spacing: 4

        Repeater {
            model: Privacy.streams

            EntryRow {
                required property var modelData
                readonly property var kind: Privacy.kinds[modelData.kind]

                width: parent.width
                icon: modelData.muted ? "mic_off" : kind.icon
                iconFilled: true
                iconTint: Theme.error
                tileFill: Qt.alpha(Theme.error, 0.16)
                title: modelData.application
                detail: [modelData.muted ? `${kind.label}, muted` : kind.label, modelData.device].filter(Boolean).join(" · ")
            }
        }
    }

    EmptyState {
        visible: !Privacy.active
        width: parent.width
        icon: "shield"
        title: "Nothing is listening"
        detail: "The microphone, camera and screen are not in use."
    }
}
