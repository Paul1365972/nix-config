pragma ComponentBehavior: Bound

import QtQuick
import qs.theme
import qs.components
import "KeyboardLayout.js" as Board

Column {
    id: root

    required property var binds
    property int held: 0
    property string selectedId: ""
    property var candidate: null

    readonly property int gap: 4
    readonly property real unit: (width + gap) / Board.unit
    readonly property var reachable: binds.filter(bind => !bind.unbound && bind.mask === held)

    signal modifierToggled(int mask)
    signal keyPicked(var drawn, var bind)

    spacing: gap

    Repeater {
        model: Board.rows

        Row {
            id: line
            required property var modelData

            spacing: root.gap

            Repeater {
                model: line.modelData

                MouseArea {
                    id: cap

                    required property var modelData
                    readonly property bool modifier: modelData.modifier > 0
                    readonly property bool down: modifier && (root.held & modelData.modifier) !== 0
                    readonly property var bind: modifier ? null : root.reachable.find(candidate => Board.carries(modelData, candidate.key)) ?? null
                    readonly property bool chosen: bind !== null && bind.id === root.selectedId
                    readonly property bool proposed: root.candidate !== null && root.candidate.mask === root.held && Board.carries(modelData, root.candidate.key)
                    readonly property color ink: chosen || down ? Theme.accentText : bind ? Theme.accentInk : Theme.textMuted

                    width: Math.round(modelData.width * root.unit) - root.gap
                    height: Math.round(root.unit) - root.gap
                    enabled: modelData.name !== null
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: modifier ? root.modifierToggled(modelData.modifier) : root.keyPicked(modelData, bind)

                    Box {
                        anchors.fill: parent
                        radius: Theme.radiusSmall
                        color: cap.chosen || cap.down ? Theme.accent
                            : cap.bind ? Qt.tint(Theme.surfaceHigh, Qt.alpha(Theme.accent, cap.containsMouse ? 0.34 : 0.2))
                            : cap.containsMouse ? Qt.tint(Theme.surfaceHigh, Theme.hover) : Theme.surfaceHigh
                        border.width: cap.proposed ? 2 : Theme.borderWidth > 1 ? 1.5 : 0
                        border.color: cap.proposed ? Theme.accentInk : Theme.frame
                        opacity: cap.enabled ? 1 : 0.4
                    }

                    Row {
                        x: 6
                        y: 4
                        spacing: 2

                        Icon {
                            visible: cap.modelData.icon !== ""
                            name: cap.modelData.icon
                            size: 13
                            color: cap.ink
                        }

                        Txt {
                            text: cap.modelData.label
                            color: cap.ink
                            font.pixelSize: 10
                            font.weight: Font.DemiBold
                        }
                    }

                    Txt {
                        anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 4 }
                        visible: cap.bind !== null
                        text: cap.bind?.label ?? ""
                        color: cap.ink
                        font.pixelSize: 10
                        font.weight: Font.Bold
                        fontSizeMode: Text.HorizontalFit
                        minimumPixelSize: 7
                        lineHeight: 0.9
                        wrapMode: Text.WordWrap
                        maximumLineCount: 2
                        verticalAlignment: Text.AlignBottom
                    }
                }
            }
        }
    }
}
