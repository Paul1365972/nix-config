import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Widgets
import qs.theme
import qs.components

Item {
    id: root

    required property ShellScreen screen
    property real maxWidth: 180

    readonly property HyprlandToplevel activeToplevel: {
        const active = Hyprland.activeToplevel;
        return active && active.workspace?.id === Hyprland.monitorFor(screen)?.activeWorkspace?.id ? active : null;
    }
    readonly property string appId: activeToplevel?.wayland?.appId ?? ""
    readonly property DesktopEntry entry: appId ? DesktopEntries.heuristicLookup(appId) : null

    visible: activeToplevel !== null
    implicitWidth: activeToplevel ? Math.min(row.implicitWidth + 8, maxWidth) : 0
    implicitHeight: 26

    RowLayout {
        id: row
        anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter; leftMargin: 4; rightMargin: 4 }
        spacing: 6

        IconImage {
            Layout.preferredWidth: 16
            Layout.preferredHeight: 16
            source: root.activeToplevel ? Quickshell.iconPath(root.entry?.icon || root.appId, "application-x-executable") : ""
            asynchronous: true
        }

        Txt {
            Layout.fillWidth: true
            text: root.activeToplevel?.title ?? ""
            font.pixelSize: Theme.fontSmall + 1
            color: Theme.barMuted
        }
    }
}
