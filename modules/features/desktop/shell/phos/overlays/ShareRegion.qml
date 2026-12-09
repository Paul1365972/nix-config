import QtQuick
import qs.theme
import qs.components

Item {
    id: root

    required property var area
    required property var outputs
    required property var windows

    readonly property var output: area === null ? null : outputs.find(candidate => candidate.name === area.output) ?? null
    readonly property real fit: output === null ? 0 : Math.min(width / area.width, (height - 64) / area.height, 1)

    signal draw

    Item {
        id: crop
        visible: root.output !== null
        anchors.horizontalCenter: parent.horizontalCenter
        y: (root.height - 64 - height) / 2
        width: root.output === null ? 0 : root.area.width * root.fit
        height: root.output === null ? 0 : root.area.height * root.fit
        clip: true

        Loader {
            active: root.output !== null
            x: -(root.area?.x ?? 0) * root.fit
            y: -(root.area?.y ?? 0) * root.fit

            sourceComponent: ShareDesk {
                width: root.output.width * root.fit
                height: root.output.height * root.fit
                output: root.output
                windows: root.windows
            }
        }
    }

    Rectangle {
        visible: crop.visible
        anchors { fill: crop; margins: -3 }
        radius: 4
        color: "transparent"
        border.width: 3
        border.color: Theme.accentInk
    }

    Row {
        visible: crop.visible
        anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 8 }
        spacing: 14

        Txt {
            anchors.verticalCenter: parent.verticalCenter
            text: root.output === null ? "" : `${root.area.width} × ${root.area.height} on ${root.area.output}`
            color: Theme.textMuted
            font.pixelSize: Theme.fontSmall + 1
        }

        Clickable {
            width: again.implicitWidth + 28
            height: 34
            radius: Theme.radius
            restColor: Theme.surfaceHigh
            showBorder: Theme.borderWidth > 1
            onClicked: root.draw()

            Txt { id: again; anchors.centerIn: parent; text: "Draw again"; font.weight: Font.Medium }
        }
    }

    Column {
        visible: !crop.visible
        anchors.centerIn: parent
        width: Math.min(parent.width - 48, 380)
        spacing: 10

        Icon {
            anchors.horizontalCenter: parent.horizontalCenter
            name: "highlight_alt"
            size: 44
            color: Theme.textFaint
        }

        Txt {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: "Share part of a screen"
            font.pixelSize: Theme.fontTitle
            font.weight: Font.DemiBold
        }

        Txt {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            text: "The picker steps aside while you drag across one screen. Escape brings it back."
            color: Theme.textMuted
            font.pixelSize: Theme.fontSmall + 1
        }

        Item { width: 1; height: 4 }

        Clickable {
            anchors.horizontalCenter: parent.horizontalCenter
            width: drawLabel.implicitWidth + 40
            height: 40
            radius: Theme.radius
            highlighted: true
            tactileShadow: Theme.hardShadow > 0
            onClicked: root.draw()

            Txt { id: drawLabel; anchors.centerIn: parent; text: "Draw a region"; color: Theme.accentText; font.weight: Font.DemiBold }
        }
    }
}
