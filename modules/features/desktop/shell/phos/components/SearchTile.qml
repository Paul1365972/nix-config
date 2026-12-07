import QtQuick
import qs.theme

MouseArea {
    id: root

    required property var modelData
    required property int index
    property bool current: false

    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor

    Glyph {
        anchors.centerIn: parent
        text: root.modelData.glyph ?? ""
        font.pixelSize: Math.round(root.height * 0.5)
        scale: root.current ? 1.18 : 1

        Behavior on scale { NumberAnimation { duration: Theme.durationFast; easing.type: Easing.OutCubic } }
    }
}
