pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import qs.services
import qs.theme

Overlay {
    id: root

    required property string icon
    required property string placeholder
    required property var results
    readonly property alias query: field.text
    property string emptyText
    property bool allowRemoval: false
    property int rowHeight: 56

    signal selected(var result, bool alternate)
    signal removeRequested(var result)

    function choose(index: int, alternate: bool): void {
        const result = results[index];
        if (!result)
            return;
        selected(result, alternate);
        Shell.active = "";
    }

    Card {
        id: sheet
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height * 0.16
        width: Math.min(640, parent.width - 32)
        height: column.implicitHeight + 24

        property real reveal: 0
        opacity: reveal
        scale: 0.96 + 0.04 * reveal
        Component.onCompleted: revealAnim.start()

        NumberAnimation {
            id: revealAnim
            target: sheet
            property: "reveal"
            from: 0
            to: 1
            duration: Theme.rice.motion === "snap" ? 120 : 190
            easing.type: Easing.OutCubic
        }

        MouseArea { anchors.fill: parent }

        ColumnLayout {
            id: column
            anchors.fill: parent
            anchors.margins: 12
            spacing: 10

            Field {
                id: field
                Layout.fillWidth: true
                implicitHeight: 50
                icon: root.icon
                placeholder: root.placeholder
                onTextChanged: list.currentIndex = 0
                onAccepted: root.choose(list.currentIndex, false)
                input.Keys.onPressed: event => {
                    if (event.key === Qt.Key_Down || (event.key === Qt.Key_J && event.modifiers & Qt.ControlModifier) || event.key === Qt.Key_Tab) {
                        list.incrementCurrentIndex();
                        event.accepted = true;
                    } else if (event.key === Qt.Key_Up || (event.key === Qt.Key_K && event.modifiers & Qt.ControlModifier) || event.key === Qt.Key_Backtab) {
                        list.decrementCurrentIndex();
                        event.accepted = true;
                    } else if (event.key === Qt.Key_Return && event.modifiers & Qt.ShiftModifier) {
                        root.choose(list.currentIndex, true);
                        event.accepted = true;
                    } else if (root.allowRemoval && event.key === Qt.Key_Delete && (event.modifiers & Qt.ShiftModifier) && root.results[list.currentIndex]) {
                        root.removeRequested(root.results[list.currentIndex]);
                        event.accepted = true;
                    }
                }
            }

            Txt {
                Layout.leftMargin: 12
                visible: list.count === 0 && root.emptyText !== ""
                text: root.emptyText
                color: Theme.textMuted
            }

            ListView {
                id: list
                Layout.fillWidth: true
                Layout.preferredHeight: Math.min(contentHeight, 7 * root.rowHeight)
                visible: count > 0
                clip: true
                model: root.results
                highlightMoveDuration: Theme.durationFast
                boundsBehavior: Flickable.StopAtBounds
                highlight: Box { radius: Theme.radius; color: Theme.surfaceHigh }

                delegate: MouseArea {
                    id: row
                    required property var modelData
                    required property int index

                    width: list.width
                    height: root.rowHeight
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onPositionChanged: list.currentIndex = index
                    onClicked: root.choose(index, false)

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 12
                        spacing: 14

                        Item {
                            Layout.preferredWidth: 34
                            Layout.preferredHeight: 34

                            IconImage {
                                anchors.fill: parent
                                visible: row.modelData.image !== undefined
                                source: row.modelData.image !== undefined ? Quickshell.iconPath(row.modelData.image, "application-x-executable") : ""
                                asynchronous: true
                            }

                            Icon {
                                anchors.centerIn: parent
                                visible: row.modelData.icon !== undefined
                                name: row.modelData.icon ?? ""
                                size: 26
                                color: Theme.accentInk
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 1

                            Txt {
                                Layout.fillWidth: true
                                text: row.modelData.title
                                font.pixelSize: Theme.fontBody + 1
                                font.weight: Font.Medium
                            }

                            Txt {
                                Layout.fillWidth: true
                                visible: text !== ""
                                text: row.modelData.detail ?? ""
                                color: Theme.textMuted
                                font.pixelSize: Theme.fontSmall
                            }
                        }

                        Icon {
                            visible: row.ListView.isCurrentItem
                            name: "keyboard_return"
                            size: 18
                            color: Theme.textFaint
                        }
                    }
                }
            }
        }
    }
}
