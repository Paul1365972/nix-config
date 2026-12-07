import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.theme
import qs.services

PanelWindow {
    required property string name
    default property alias content: stage.data

    screen: Shell.screen
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: Theme.scrim
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: `phos-overlay-${name}`
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    MouseArea {
        anchors.fill: parent
        onClicked: Shell.active = ""
    }

    FocusScope {
        id: stage
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: Shell.active = ""
    }
}
