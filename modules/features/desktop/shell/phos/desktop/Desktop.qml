import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.UPower
import Quickshell.Wayland
import qs.theme
import qs.services

PanelWindow {
    id: root

    readonly property bool uncovered: (Hyprland.monitorFor(screen)?.activeWorkspace?.toplevels.values.length ?? 0) === 0
    readonly property bool allowMotion: uncovered && !Look.editing && !UPower.onBattery && !Theme.reducedMotion

    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: Theme.background
    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "phos-wallpaper"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: mouse => {
            if (mouse.button === Qt.RightButton)
                Shell.openMenu(root.screen, mouse.x, mouse.y);
            else
                Shell.closeMenu();
        }
    }

    DesktopScene {
        anchors.fill: parent
        screen: root.screen
        editMode: false
        animated: root.allowMotion
    }
}
