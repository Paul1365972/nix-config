pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.theme
import qs.services
import qs.components
import ".."

WidgetCard {
    id: root

    readonly property bool staged: host.editMode
    readonly property bool single: face === "line"
    readonly property bool reading: visible && !staged && !Occlusion.covered(QsWindow.window?.screen ?? null, Qt.rect(host.x, host.y, host.width, host.height))
    readonly property bool permitted: reading && options.lookup
    readonly property string phase: staged ? "lyrics" : Lyrics.phase
    readonly property var lines: staged ? sampleLines : Lyrics.lines
    readonly property int index: staged ? 1 : Lyrics.index
    readonly property string currentLine: lines[index]?.text || "♪"
    readonly property var sampleLines: [
        { text: "The words of the song appear here" },
        { text: "each line in time with the music" },
        { text: "and the one being sung stands out" }
    ]
    readonly property var notices: ({
        idle: { icon: "music_off", text: "Nothing playing" },
        loading: { icon: "search", text: "Looking for lyrics…" },
        instrumental: { icon: "piano", text: "Instrumental" },
        none: { icon: "lyrics", text: "No lyrics for this track" },
        failed: { icon: "cloud_off", text: "lrclib.net did not answer" },
        consent: {
            icon: "lyrics",
            text: single ? "Ask lrclib.net for lyrics?" : "Lyrics come from lrclib.net. Looking them up sends each track's title, artist, album and length there, only while this widget is on screen."
        }
    })
    readonly property var notice: notices[phase] ?? null

    implicitWidth: single ? 460 : 340
    implicitHeight: single ? 52 : 214

    onReadingChanged: Lyrics.readers += reading ? 1 : -1
    onPermittedChanged: Lyrics.permits += permitted ? 1 : -1
    Component.onDestruction: {
        Lyrics.readers -= reading ? 1 : 0;
        Lyrics.permits -= permitted ? 1 : 0;
    }

    ColumnLayout {
        anchors { fill: parent; margins: 12 }
        spacing: 8

        WidgetHeading {
            visible: !root.single
            Layout.fillWidth: true
            icon: "lyrics"
            title: root.staged || Lyrics.title === "" ? "Lyrics" : Lyrics.title
            detail: root.staged ? "lrclib.net" : Lyrics.artist
            badge: !root.staged && Lyrics.approximate ? "unsynced" : ""
        }

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            ListView {
                id: verse

                anchors.fill: parent
                visible: !root.single && root.notice === null
                clip: true
                interactive: false
                model: root.lines
                currentIndex: Math.max(0, root.index)
                highlightRangeMode: ListView.StrictlyEnforceRange
                preferredHighlightBegin: height / 2 - 16
                preferredHighlightEnd: height / 2 + 16
                highlightMoveDuration: Theme.durationSlow

                delegate: Txt {
                    required property var modelData
                    required property int index

                    readonly property bool current: index === root.index
                    readonly property real inset: Math.min(y - verse.contentY, verse.contentY + verse.height - y - height)

                    width: verse.width
                    topPadding: 4
                    bottomPadding: 4
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.WordWrap
                    maximumLineCount: 2
                    text: modelData.text || "♪"
                    color: current ? Theme.text : Theme.textMuted
                    opacity: Math.max(0, Math.min(1, inset / 24 + 0.3))
                    font.pixelSize: Theme.fontBody + 1
                    font.weight: current ? Font.Bold : Font.Medium
                }
            }

            RowLayout {
                anchors.fill: parent
                visible: root.single && root.notice === null
                spacing: 10

                Icon {
                    name: "lyrics"
                    size: 18
                    color: Theme.accentInk
                }

                Txt {
                    id: strip

                    Layout.fillWidth: true
                    text: root.currentLine
                    font.pixelSize: Theme.fontTitle
                    font.weight: Font.Bold
                    onTextChanged: arrive.restart()

                    NumberAnimation {
                        id: arrive
                        target: strip
                        property: "opacity"
                        from: 0.2
                        to: 1
                        duration: Theme.durationSlow
                        easing.type: Easing.OutCubic
                    }
                }
            }

            GridLayout {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width
                visible: root.notice !== null
                flow: root.single ? GridLayout.LeftToRight : GridLayout.TopToBottom
                columnSpacing: 10
                rowSpacing: 8

                Icon {
                    visible: root.single || root.phase !== "consent"
                    Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter
                    name: root.notice?.icon ?? ""
                    size: root.single ? 18 : 26
                    color: Theme.textFaint
                }

                Txt {
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignVCenter
                    horizontalAlignment: root.single ? Text.AlignLeft : Text.AlignHCenter
                    wrapMode: Text.WordWrap
                    maximumLineCount: root.single ? 1 : 5
                    text: root.notice?.text ?? ""
                    color: Theme.textMuted
                    font.pixelSize: root.single ? Theme.fontBody : Theme.fontSmall + 1
                }

                Chip {
                    visible: root.phase === "consent"
                    Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter
                    implicitHeight: 30
                    icon: "check"
                    label: root.single ? "Allow" : "Allow lookups"
                    highlighted: true
                    onClicked: Look.setWidgetOption(root.host.widgetId, "lookup", true)
                }
            }
        }
    }
}
