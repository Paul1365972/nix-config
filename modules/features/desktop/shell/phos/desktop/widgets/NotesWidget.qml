pragma ComponentBehavior: Bound

import QtQuick
import qs.theme
import qs.services
import qs.components
import ".."

WidgetCard {
    id: root

    readonly property var boards: ({ small: Qt.size(320, 200), medium: Qt.size(400, 260), large: Qt.size(520, 340) })
    readonly property size boardSize: boards[options.size] ?? boards.medium

    implicitWidth: boardSize.width + 24
    implicitHeight: heading.implicitHeight + boardSize.height + 32

    WidgetHeading {
        id: heading
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: 12 }
        icon: "sticky_note_2"
        title: "Notes"
        detail: Notes.count === 1 ? "1 note" : `${Notes.count} notes`

        IconButton {
            implicitWidth: 28
            implicitHeight: 28
            restColor: Theme.bannerTint
            showBorder: true
            icon: "add"
            iconSize: 18
            iconColor: root.bannerInk
            onClicked: Notes.add("")
        }
    }

    Item {
        id: board
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom; top: heading.bottom; margins: 12; topMargin: 8 }

        Txt {
            visible: Notes.count === 0
            anchors.centerIn: parent
            text: "No notes. Add one with the plus."
            color: Theme.textFaint
            font.pixelSize: Theme.fontSmall
        }

        Repeater {
            model: Notes.ids

            StickyNote {
                board: board
            }
        }
    }
}
