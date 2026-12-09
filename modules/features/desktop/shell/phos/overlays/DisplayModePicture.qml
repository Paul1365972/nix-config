import QtQuick
import qs.components

Item {
    id: root

    required property string mode
    required property color ink
    required property color paper
    required property color line

    readonly property bool laptopLit: mode !== "external"
    readonly property bool externalLit: mode !== "laptop"

    implicitWidth: 136
    implicitHeight: 78

    Item {
        id: laptop
        x: 6
        y: 32
        width: 54
        height: 38

        Screen {
            id: laptopScreen
            x: 5
            width: 44
            height: 30
            lit: root.laptopLit
            pictured: root.mode !== "extend"
            ink: root.ink
            paper: root.paper
            line: root.line
        }

        Rectangle {
            y: 32
            width: parent.width
            height: 4
            radius: 2
            color: root.line
        }
    }

    Item {
        id: external
        x: 70
        y: 6
        width: 62
        height: 54

        Screen {
            id: externalScreen
            width: parent.width
            height: 40
            lit: root.externalLit
            pictured: root.mode !== "extend"
            ink: root.ink
            paper: root.paper
            line: root.line
        }

        Rectangle {
            x: (parent.width - width) / 2
            y: 40
            width: 6
            height: 8
            color: root.line
        }

        Rectangle {
            x: (parent.width - width) / 2
            y: 48
            width: 26
            height: 3
            radius: 1.5
            color: root.line
        }
    }

    Rectangle {
        visible: root.mode === "extend"
        x: laptop.x + laptopScreen.x + 22
        y: 36
        width: external.x + 22 - x
        height: 16
        radius: 3
        color: root.paper
        border.width: 2
        border.color: root.ink

        Rectangle {
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: 2 }
            height: 3
            radius: 1
            color: root.ink
        }
    }

    component Screen: Rectangle {
        id: screen

        property color ink
        property color paper
        property color line
        property bool lit
        property bool pictured

        radius: 3
        color: lit ? ink : "transparent"
        border.width: 2
        border.color: lit ? ink : line

        Icon {
            visible: screen.lit && screen.pictured
            anchors.centerIn: parent
            name: "landscape"
            size: Math.round(screen.height * 0.62)
            filled: true
            color: screen.paper
        }
    }
}
