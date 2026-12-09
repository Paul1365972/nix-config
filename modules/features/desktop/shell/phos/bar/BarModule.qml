import QtQuick
import Quickshell
import qs.theme
import qs.services
import qs.components

BarChip {
    id: root

    required property BarSlot slot
    property bool clickable: true
    property bool available: true
    property string unavailableReason: ""
    property bool idle: false
    property string idleReason: ""
    property bool hidesWhenIdle: options.hideWhenIdle === true
    default property alias activeContent: activeLayer.data

    readonly property bool shown: available && !(idle && hidesWhenIdle)
    readonly property string absenceReason: !available ? unavailableReason : shown ? "" : idleReason
    readonly property real displayWidth: idle ? implicitHeight : implicitWidth
    readonly property ShellScreen screen: slot.screen
    readonly property string face: slot.face
    readonly property var options: slot.options
    readonly property string panelName: slot.module.panel ?? ""
    readonly property bool interactive: !slot.preview
    readonly property bool panelOpen: panelName !== "" && Shell.isOpen(panelName, screen)

    highlighted: panelOpen
    showBorder: pillFrame || chipBorder && !idle
    enabled: clickable && interactive
    hoverEnabled: enabled

    onClicked: mouse => {
        if (panelName !== "" && mouse.button === Qt.LeftButton)
            Shell.toggle(panelName, screen);
    }

    Item {
        anchors.fill: parent
        clip: root.width < root.implicitWidth
        opacity: root.idle ? 0 : 1
        visible: opacity > 0

        Behavior on opacity { NumberAnimation { duration: Theme.duration; easing.type: root.idle ? Easing.OutCubic : Easing.InQuad } }

        Item {
            id: activeLayer
            width: Math.max(parent.width, root.implicitWidth)
            height: parent.height
        }
    }

    Icon {
        x: (root.implicitHeight - width) / 2
        anchors.verticalCenter: parent.verticalCenter
        name: root.slot.module.icon
        size: 17
        filled: root.highlighted
        color: root.highlighted ? Theme.accentText : Theme.barMuted
        opacity: root.idle && root.shown ? 1 : 0
        visible: opacity > 0

        Behavior on opacity { NumberAnimation { duration: Theme.durationFast; easing.type: Easing.OutCubic } }
    }
}
