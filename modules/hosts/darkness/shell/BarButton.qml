import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root

    property string icon
    property string label
    property bool selected
    property bool closable

    signal clicked
    signal closed

    implicitWidth: row.implicitWidth + 28
    implicitHeight: 44
    radius: 10
    color: selected ? Theme.crimson : area.containsMouse ? Theme.raised : "transparent"

    MouseArea {
        id: area

        anchors.fill: parent
        hoverEnabled: true
        onClicked: root.clicked()
    }

    RowLayout {
        id: row

        anchors { fill: parent; leftMargin: 14; rightMargin: root.closable ? 6 : 14 }
        spacing: 8

        Icon {
            visible: root.icon !== ""
            text: root.icon
        }

        Label {
            Layout.fillWidth: true
            visible: root.label !== ""
            text: root.label
        }

        Icon {
            visible: root.closable
            text: "close"
            size: 24

            MouseArea {
                anchors { fill: parent; margins: -8 }
                onClicked: root.closed()
            }
        }
    }
}
