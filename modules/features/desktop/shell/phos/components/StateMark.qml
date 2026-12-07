import QtQuick
import qs.theme

Item {
    id: root

    property string tone: "good"

    readonly property bool crisp: Theme.borderWidth > 1
    readonly property var glyphs: ({ warning: "pending", error: "error" })
    readonly property bool flagged: glyphs[tone] !== undefined
    readonly property bool lit: tone === "good"

    implicitWidth: 12
    implicitHeight: 12

    Rectangle {
        visible: !root.flagged
        anchors.centerIn: parent
        width: 10
        height: 10
        radius: Theme.radiusFull
        color: !root.lit ? "transparent" : root.crisp ? Theme.accent : Theme.accentInk
        border.width: root.lit && !root.crisp ? 0 : 1.5
        border.color: root.lit ? Theme.frame : Theme.textFaint
        antialiasing: true
    }

    Icon {
        visible: root.flagged
        anchors.centerIn: parent
        name: root.glyphs[root.tone] ?? ""
        size: 15
        filled: true
        color: root.tone === "error" ? Theme.error : Theme.warning
    }
}
