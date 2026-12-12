import QtQuick
import Quickshell
import qs.theme
import qs.services

Column {
    required property string name
    property bool nested: false
    property int cardWidth: 380
    property Item anchorItem: Bars.anchor(name, screen)

    readonly property ShellScreen screen: Shell.screen
    readonly property var barWindow: Bars.window(screen)
    readonly property int contentLimit: Math.max(0, (screen?.height ?? 1000) - Theme.barExclusiveZone - 30 - Theme.hardShadow - 2 * Theme.padding)
    readonly property int contentSpacing: Theme.spacing + 4

    spacing: contentSpacing
    focus: true

    signal backRequested

    Keys.onEscapePressed: nested ? backRequested() : Shell.close()
}
