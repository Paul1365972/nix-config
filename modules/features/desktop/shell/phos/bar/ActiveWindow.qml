import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Widgets
import qs.theme
import qs.components

RowLayout {
    id: root

    required property ShellScreen screen

    readonly property HyprlandToplevel toplevel: {
        const active = Hyprland.activeToplevel;
        return active && active.workspace?.id === Hyprland.monitorFor(screen)?.activeWorkspace?.id ? active : null;
    }
    readonly property string appId: toplevel?.wayland?.appId ?? ""
    readonly property DesktopEntry entry: appId ? DesktopEntries.heuristicLookup(appId) : null

    spacing: 8
    visible: toplevel !== null
    opacity: visible ? 1 : 0

    Behavior on opacity {
        NumberAnimation {
            duration: Theme.duration
        }
    }

    IconImage {
        Layout.preferredWidth: 18
        Layout.preferredHeight: 18
        source: Quickshell.iconPath(root.entry?.icon ?? root.appId, "application-x-executable")
        asynchronous: true
    }

    Txt {
        Layout.fillWidth: true
        text: root.toplevel?.title ?? ""
        color: Theme.textMuted
    }
}
