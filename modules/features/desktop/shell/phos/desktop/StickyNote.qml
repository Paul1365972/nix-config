import QtQuick
import qs.theme
import qs.services
import qs.components

Item {
    id: root

    required property string modelData
    required property Item board

    readonly property var note: Notes.find(modelData) ?? ({ text: "", tone: "accent", x: 0, y: 0, z: 0 })
    readonly property var tints: ({
        accent: Theme.accent,
        secondary: Theme.secondary,
        warning: Theme.warning,
        banner: Theme.bannerTint,
        bannerSecondary: Theme.bannerSecondary,
        power: Theme.powerTint
    })
    readonly property color tint: tints[note.tone] ?? Theme.accent
    readonly property bool bright: tint.r * 0.299 + tint.g * 0.587 + tint.b * 0.114 > 0.55
    readonly property color ink: bright === Theme.light ? Theme.text : Theme.background
    readonly property int stripHeight: 22
    readonly property real reachX: Math.max(0, board.width - width)
    readonly property real reachY: Math.max(0, board.height - height)
    readonly property bool engaged: editor.activeFocus || hover.hovered || grip.pressed

    readonly property point home: Qt.point(Math.min(reachX, note.x), Math.min(reachY, note.y))

    property point lifted

    x: grip.pressed ? lifted.x : home.x
    y: grip.pressed ? lifted.y : home.y
    z: note.z
    width: 128
    height: Math.min(board.height, Math.max(96, editor.contentHeight + stripHeight + 18))

    HoverHandler {
        id: hover
    }

    Rectangle {
        visible: Theme.hardShadow > 0
        x: Theme.look.key === "sekaipop" ? 0 : Theme.hardShadow
        y: Theme.hardShadow
        width: parent.width
        height: parent.height
        radius: paper.radius
        color: Theme.shadowColor
    }

    Box {
        id: paper
        anchors.fill: parent
        radius: Math.min(6, Theme.radiusSmall)
        color: root.tint
        border.width: Theme.borderWidth
        border.color: Theme.borderWidth > 1 ? Theme.frame : Qt.alpha(root.ink, 0.22)
        clip: true

        Rectangle {
            width: parent.width
            height: root.stripHeight
            color: Qt.alpha(root.ink, 0.1)
        }

        MouseArea {
            id: grip

            property point origin
            property point start

            width: parent.width
            height: root.stripHeight
            cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
            onPressed: mouse => {
                origin = mapToItem(root.board, mouse.x, mouse.y);
                start = root.home;
                root.lifted = start;
                Notes.raise(root.modelData);
            }
            onPositionChanged: mouse => {
                const spot = mapToItem(root.board, mouse.x, mouse.y);
                root.lifted = Qt.point(
                    Math.max(0, Math.min(root.reachX, start.x + spot.x - origin.x)),
                    Math.max(0, Math.min(root.reachY, start.y + spot.y - origin.y)));
            }
            onReleased: Notes.move(root.modelData, root.lifted.x, root.lifted.y)
        }

        Row {
            anchors { right: parent.right; rightMargin: 3; verticalCenter: grip.verticalCenter }
            spacing: 1
            opacity: root.engaged ? 1 : 0

            Behavior on opacity { NumberAnimation { duration: Theme.durationFast; easing.type: Easing.OutCubic } }

            NoteAction {
                icon: "palette"
                onClicked: Notes.cycleTone(root.modelData)
            }

            NoteAction {
                icon: "close"
                onClicked: Notes.remove(root.modelData)
            }
        }

        TextEdit {
            id: editor
            anchors { fill: parent; topMargin: root.stripHeight + 6; leftMargin: 10; rightMargin: 10; bottomMargin: 8 }
            color: root.ink
            selectionColor: root.ink
            selectedTextColor: root.tint
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSmall + 1
            font.weight: Font.Medium
            wrapMode: TextEdit.Wrap
            textFormat: TextEdit.PlainText
            selectByMouse: true
            onTextChanged: {
                if (activeFocus)
                    Notes.write(root.modelData, text);
            }
            onActiveFocusChanged: {
                if (activeFocus)
                    Notes.raise(root.modelData);
            }
            Keys.onEscapePressed: focus = false

            Binding on text {
                when: !editor.activeFocus
                value: root.note.text
                restoreMode: Binding.RestoreNone
            }

            Txt {
                visible: editor.text === "" && !editor.activeFocus
                text: "Write here"
                color: Qt.alpha(root.ink, 0.5)
                font.pixelSize: Theme.fontSmall + 1
            }
        }
    }

    component NoteAction: IconButton {
        implicitWidth: 20
        implicitHeight: 20
        iconSize: 13
        iconColor: root.ink
    }
}
