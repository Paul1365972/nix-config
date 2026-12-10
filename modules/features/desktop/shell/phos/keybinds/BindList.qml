pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components
import "KeyboardLayout.js" as Board

ListView {
    id: root

    required property var groups
    property string filter: ""
    property string selectedId: ""

    readonly property string wanted: filter.trim().toLowerCase()
    readonly property var lines: {
        const shown = [];
        for (const section of groups) {
            const rows = section.rows.filter(row => wanted === "" || `${section.title} ${row.label} ${row.binds.map(bind => bind.chord).join(" ")}`.toLowerCase().includes(wanted));
            if (rows.length > 0)
                shown.push({ title: section.title, row: null });
            for (const row of rows)
                shown.push({ title: "", row: row });
        }
        return shown;
    }

    signal picked(var bind)

    clip: true
    spacing: 2
    boundsBehavior: Flickable.StopAtBounds
    model: lines

    delegate: Item {
        id: line

        required property var modelData
        readonly property bool heading: modelData.row === null

        width: root.width
        height: heading ? 34 : Math.max(34, chords.implicitHeight + 6)

        Txt {
            visible: line.heading
            anchors { left: parent.left; bottom: parent.bottom; bottomMargin: 4 }
            text: line.modelData.title
            color: Theme.accentInk
            font.pixelSize: Theme.fontSmall
            font.weight: Font.DemiBold
            font.letterSpacing: 1.4
            font.capitalization: Font.AllUppercase
        }

        RowLayout {
            visible: !line.heading
            anchors.fill: parent
            spacing: 12

            Txt {
                Layout.fillWidth: true
                text: line.modelData.row?.label ?? ""
                color: Theme.textMuted

                TapHandler {
                    onTapped: root.picked(line.modelData.row.binds[0])
                }
            }

            Flow {
                id: chords
                Layout.maximumWidth: root.width * 0.68
                Layout.alignment: Qt.AlignVCenter
                layoutDirection: Qt.RightToLeft
                spacing: 4

                Repeater {
                    model: line.modelData.row?.binds ?? []

                    Clickable {
                        id: choice

                        required property var modelData

                        implicitWidth: Math.max(chord.implicitWidth, unbound.implicitWidth) + 8
                        implicitHeight: 32
                        radius: Theme.radiusSmall
                        highlighted: modelData.id === root.selectedId
                        highlightColor: Qt.alpha(Theme.accent, 0.3)
                        onClicked: root.picked(modelData)

                        KeyChord {
                            id: chord
                            visible: !choice.modelData.unbound
                            anchors.centerIn: parent
                            caps: choice.modelData.unbound ? [] : Board.caps(choice.modelData.mask, choice.modelData.key, Keymap.spellings)
                        }

                        Txt {
                            id: unbound
                            visible: choice.modelData.unbound
                            anchors.centerIn: parent
                            text: "Unbound"
                            color: Theme.textFaint
                            font.pixelSize: Theme.fontSmall
                        }

                        Box {
                            visible: choice.modelData.changed || choice.modelData.pending
                            anchors { right: parent.right; top: parent.top }
                            width: 7
                            height: 7
                            radius: 4
                            color: choice.modelData.pending ? Theme.warning : Theme.accent
                        }
                    }
                }
            }
        }
    }
}
