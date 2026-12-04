import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.theme
import qs.services

PanelWindow {
    id: root

    required property string name
    default property alias content: stage.data
    property bool dimBackground: true

    readonly property bool open: Panels.overlay === name

    signal opened

    screen: Panels.focusedScreen
    visible: false
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: `phos-${name}`
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    onOpenChanged: {
        if (open) {
            visible = true;
            opened();
        } else {
            hide.restart();
        }
    }

    Timer {
        id: hide

        interval: Theme.duration
        onTriggered: {
            if (!root.open)
                root.visible = false;
        }
    }

    Rectangle {
        anchors.fill: parent
        color: root.dimBackground ? Theme.scrim : "transparent"
        opacity: root.open ? 1 : 0

        Behavior on opacity {
            NumberAnimation {
                duration: Theme.duration
                easing.type: Easing.OutCubic
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: Panels.overlay = ""
        }
    }

    Item {
        id: stage

        anchors.fill: parent
        opacity: root.open ? 1 : 0
        scale: root.open ? 1 : 0.97

        Behavior on opacity {
            NumberAnimation {
                duration: Theme.duration
                easing.type: Easing.OutCubic
            }
        }
        Behavior on scale {
            NumberAnimation {
                duration: Theme.duration
                easing.type: Easing.OutCubic
            }
        }

        Keys.onEscapePressed: Panels.overlay = ""
    }
}
