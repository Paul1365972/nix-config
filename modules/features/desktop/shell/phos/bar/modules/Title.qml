import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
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

    idle: activeToplevel === null
    idleReason: "Appears when a window has focus"
    hidesWhenIdle: true
    clickable: false
    opacity: slot.elasticWidth < 40 ? 0 : 1
    implicitWidth: Math.min(row.implicitWidth + padding * 2, slot.elasticWidth)

    RowLayout {
        id: row
        anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter; leftMargin: root.padding; rightMargin: root.padding }
        spacing: 6
        clip: true

        AppIcon {
            visible: root.options.icon && root.activeToplevel !== null
            Layout.preferredWidth: 16
            Layout.preferredHeight: 16
            size: 16
            icon: root.entry?.icon ?? ""
            application: root.appId ?? ""
            fallbackColor: Theme.barMuted
        }

        Txt {
            Layout.fillWidth: true
            text: root.activeToplevel?.title ?? ""
            font.pixelSize: Theme.fontSmall + 1
            color: Theme.barMuted
        }
    }
}
