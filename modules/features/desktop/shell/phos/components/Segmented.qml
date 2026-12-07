pragma ComponentBehavior: Bound

import QtQuick
import qs.theme

Item {
    id: root

    property var options: []
    property string currentKey

    signal selected(string key)

    readonly property int currentIndex: options.findIndex(option => option.key === currentKey)
    readonly property int inset: Theme.borderWidth + 2
    readonly property real segmentWidth: options.length > 0 ? (width - inset * 2) / options.length : 0
    readonly property bool iconic: options.some(option => Boolean(option.icon))

    implicitWidth: inset * 2 + options.length * (Math.ceil(widestLabel.advanceWidth) + (iconic ? 45 : 24))
    implicitHeight: 34

    TextMetrics {
        id: widestLabel
        text: root.options.reduce((longest, option) => (option.label ?? "").length > longest.length ? option.label : longest, "")
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSmall + 1
        font.weight: Font.Bold
    }

    Box {
        anchors.fill: parent
        radius: Theme.radiusFull
        color: Theme.surfaceHigh
        border.width: Theme.borderWidth > 1 ? Theme.borderWidth : 0
        border.color: Theme.frame
    }

    Box {
        visible: root.currentIndex >= 0
        x: root.inset + Math.max(0, root.currentIndex) * root.segmentWidth
        y: root.inset
        width: root.segmentWidth
        height: root.height - root.inset * 2
        radius: Theme.radiusFull
        color: Theme.accent
        border.width: Theme.borderWidth > 1 ? 1.5 : 0
        border.color: Theme.frame

        Behavior on x {
            NumberAnimation {
                duration: Theme.duration
                easing.type: Theme.look.motion === "spring" ? Easing.OutBack : Easing.OutCubic
                easing.overshoot: 1.1
            }
        }
    }

    Row {
        x: root.inset
        y: root.inset
        height: root.height - root.inset * 2

        Repeater {
            model: root.options

            MouseArea {
                id: segment

                required property var modelData
                required property int index

                readonly property bool current: index === root.currentIndex
                readonly property color ink: current ? Theme.accentText : containsMouse ? Theme.text : Theme.textMuted

                width: root.segmentWidth
                height: parent.height
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.selected(modelData.key)

                Row {
                    anchors.centerIn: parent
                    spacing: 5

                    Icon {
                        visible: Boolean(segment.modelData.icon)
                        anchors.verticalCenter: parent.verticalCenter
                        name: segment.modelData.icon ?? ""
                        size: 16
                        filled: segment.current
                        color: segment.ink
                    }

                    Txt {
                        anchors.verticalCenter: parent.verticalCenter
                        text: segment.modelData.label ?? ""
                        color: segment.ink
                        font.pixelSize: Theme.fontSmall + 1
                        font.weight: Font.Bold
                    }
                }
            }
        }
    }
}
