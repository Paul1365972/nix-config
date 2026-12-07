import QtQuick
import Quickshell
import qs.theme
import qs.services
import qs.components

Clickable {
    id: root

    required property DockContent dock
    property string icon
    property string panel
    property bool anchorsPanel: false
    property bool lit: panel !== "" && Shell.isOpen(panel, dock.screen)
    property int badge: 0
    default property alias content: row.data

    readonly property bool shown: Look.dock
    readonly property var window: QsWindow.window
    readonly property real lift: dock.popoutLift
    readonly property color ink: lit ? Theme.accentText : Theme.barText

    implicitWidth: Math.max(36, row.implicitWidth + 14)
    implicitHeight: 36
    radius: Theme.radiusFull
    highlighted: lit
    restColor: Qt.alpha(Theme.barText, 0.08)
    enabled: !dock.preview
    hoverEnabled: !dock.preview

    Component.onCompleted: {
        if (anchorsPanel && !dock.preview)
            Bars.setAnchor(panel, dock.screen, root);
    }
    Component.onDestruction: Bars.clearAnchor(panel, dock.screen, root)

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 7

        Icon {
            visible: root.icon !== ""
            anchors.verticalCenter: parent.verticalCenter
            name: root.icon
            size: 19
            filled: root.lit
            color: root.ink
        }
    }

    Rectangle {
        visible: root.badge > 0
        anchors { right: parent.right; top: parent.top; rightMargin: -3; topMargin: -3 }
        width: Math.max(16, count.implicitWidth + 8)
        height: 16
        radius: Theme.radiusFull
        color: Theme.accent
        border.width: 1.5
        border.color: Theme.barSurface

        Txt {
            id: count
            anchors.centerIn: parent
            text: root.badge
            font.pixelSize: 10
            font.weight: Font.ExtraBold
            color: Theme.accentText
        }
    }
}
