import QtQuick

Rectangle {
    id: root

    required property string icon
    required property string label
    property string detail

    signal triggered

    implicitWidth: 176
    implicitHeight: 150
    radius: 12
    color: activeFocus ? Theme.crimson : Theme.deep
    activeFocusOnTab: true

    Keys.onReturnPressed: triggered()
    Keys.onEnterPressed: triggered()
    Keys.onSpacePressed: triggered()

    Icon {
        id: glyph

        anchors { left: parent.left; top: parent.top; margins: 18 }
        text: root.icon
        size: 40
        color: root.activeFocus ? Theme.cream : Theme.gold
    }

    Label {
        anchors { right: parent.right; rightMargin: 18; verticalCenter: glyph.verticalCenter }
        text: root.detail
        color: root.activeFocus ? Theme.cream : Theme.muted
        font.pixelSize: 16
        font.weight: Font.DemiBold
    }

    Label {
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 18 }
        text: root.label
        font.pixelSize: 22
        wrapMode: Text.Wrap
        maximumLineCount: 2
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        onEntered: root.forceActiveFocus()
        onClicked: root.triggered()
    }
}
