import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Widgets
import qs.theme
import qs.components
import ".."

BarModule {
    id: root

    readonly property HyprlandToplevel activeToplevel: {
        const active = Hyprland.activeToplevel;
        return active && active.workspace?.id === Hyprland.monitorFor(screen)?.activeWorkspace?.id ? active : null;
    }
    readonly property string appId: activeToplevel?.wayland?.appId ?? ""
    readonly property DesktopEntry entry: appId ? DesktopEntries.heuristicLookup(appId) : null
    readonly property int padX: pillFrame ? 12 : 4

    shown: activeToplevel !== null
    clickable: false
    clip: true
    opacity: slot.elasticWidth < 40 ? 0 : 1
    implicitWidth: Math.min(row.implicitWidth + padX * 2, slot.elasticWidth)

    RowLayout {
        id: row
        anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter; leftMargin: root.padX; rightMargin: root.padX }
        spacing: 6

        IconImage {
            visible: root.options.icon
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
