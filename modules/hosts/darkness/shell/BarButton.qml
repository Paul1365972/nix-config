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

    implicitWidth: row.implicitWidth + 22
    implicitHeight: 32
    radius: 8
    color: selected ? Theme.crimson : area.containsMouse ? Theme.raised : "transparent"

    MouseArea {
        id: area

        anchors.fill: parent
        hoverEnabled: true
        onClicked: root.clicked()
    }

    RowLayout {
        id: row

        anchors { fill: parent; leftMargin: 11; rightMargin: root.closable ? 5 : 11 }
        spacing: 6

        Icon {
            visible: root.icon !== ""
            text: root.icon
            size: 22
        }

        Label {
            Layout.fillWidth: true
            visible: root.label !== ""
            text: root.label
            font.pixelSize: 17
        }

        Icon {
            visible: root.closable
            text: "close"
            size: 20

            MouseArea {
                anchors { fill: parent; margins: -8 }
                onClicked: root.closed()
            }
        }
    }
}
