pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.theme
import qs.services
import qs.components

Overlay {
    id: root

    property var entries: []
    property string query: ""
    property int current: 0

    readonly property var results: entries.filter(entry => entry.text.toLowerCase().includes(query.toLowerCase())).slice(0, 60)

    function pick(entry: var): void {
        Quickshell.execDetached(["sh", "-c", "printf '%s' \"$1\" | cliphist decode | wl-copy", "sh", entry.line]);
        Panels.overlay = "";
    }

    function remove(entry: var): void {
        Quickshell.execDetached(["sh", "-c", "printf '%s' \"$1\" | cliphist delete", "sh", entry.line]);
        entries = entries.filter(candidate => candidate !== entry);
    }

    name: "clipboard"
    onOpened: {
        field.text = "";
        current = 0;
        field.input.forceActiveFocus();
        reader.running = true;
    }
    onQueryChanged: current = 0

    Process {
        id: reader

        command: ["cliphist", "list"]
        stdout: StdioCollector {
            onStreamFinished: root.entries = text.split("\n").filter(line => line.includes("\t")).map(line => {
                    const body = line.slice(line.indexOf("\t") + 1);
                    const image = body.startsWith("[[ binary data");
                    return { line, image, text: image ? "Image" : body };
                })
        }
    }

    Box {
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height * 0.16
        width: 640
        height: column.implicitHeight + 24
        radius: Theme.radiusLarge
        color: Theme.panel
        border.width: 1
        border.color: Qt.alpha(Theme.outline, 0.9)

        ColumnLayout {
            id: column

            anchors.fill: parent
            anchors.margins: 12
            spacing: 10

            Field {
                id: field

                Layout.fillWidth: true
                implicitHeight: 50
                icon: "content_paste"
                placeholder: "Search clipboard   ·   Shift+Delete removes"
                onTextChanged: root.query = text
                onAccepted: {
                    if (root.results[root.current])
                        root.pick(root.results[root.current]);
                }
                input.Keys.onPressed: event => {
                    if (event.key === Qt.Key_Down || event.key === Qt.Key_Tab) {
                        root.current = Math.min(root.results.length - 1, root.current + 1);
                        event.accepted = true;
                    } else if (event.key === Qt.Key_Up || event.key === Qt.Key_Backtab) {
                        root.current = Math.max(0, root.current - 1);
                        event.accepted = true;
                    } else if (event.key === Qt.Key_Delete && event.modifiers & Qt.ShiftModifier && root.results[root.current]) {
                        root.remove(root.results[root.current]);
                        event.accepted = true;
                    } else if (event.key === Qt.Key_Escape) {
                        Panels.overlay = "";
                        event.accepted = true;
                    }
                }
            }

            Txt {
                visible: root.results.length === 0
                Layout.leftMargin: 12
                text: root.entries.length === 0 ? "Nothing copied yet" : "No match"
                color: Theme.textMuted
            }

            ListView {
                id: list

                Layout.fillWidth: true
                Layout.preferredHeight: Math.min(contentHeight, 8 * 48)
                visible: count > 0
                clip: true
                model: root.results
                currentIndex: root.current
                highlightMoveDuration: Theme.durationFast
                boundsBehavior: Flickable.StopAtBounds
                highlight: Box {
                    radius: Theme.radius
                    color: Theme.surfaceHigh
                }

                delegate: MouseArea {
                    id: row

                    required property var modelData
                    required property int index

                    width: list.width
                    height: 48
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onPositionChanged: root.current = index
                    onClicked: root.pick(modelData)

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 14
                        anchors.rightMargin: 14
                        spacing: 12

                        Icon {
                            name: row.modelData.image ? "image" : "notes"
                            size: 20
                            color: Theme.textMuted
                        }

                        Txt {
                            Layout.fillWidth: true
                            text: row.modelData.text.replace(/\s+/g, " ")
                            maximumLineCount: 1
                        }
                    }
                }
            }
        }
    }
}
