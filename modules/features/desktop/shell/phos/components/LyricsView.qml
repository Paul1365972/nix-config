pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.services
import qs.theme

Item {
    id: root

    required property bool reading
    required property bool lookup
    property bool single: false
    property bool staged: false
    property string consentLabel: "Allow lookups"
    signal consent

    readonly property bool permitted: reading && lookup
    readonly property string phase: staged ? "staged" : Lyrics.phase
    readonly property var lines: Lyrics.lines
    readonly property int index: Lyrics.index
    readonly property string currentLine: lines[index]?.text || "♪"
    readonly property var notices: ({
        staged: { icon: "lyrics", text: "Lyrics of the playing track" },
        idle: { icon: "music_off", text: "Nothing playing" },
        loading: { icon: "search", text: "Looking for lyrics…" },
        instrumental: { icon: "piano", text: "Instrumental" },
        none: { icon: "lyrics", text: "No lyrics for this track" },
        failed: { icon: "cloud_off", text: "lrclib.net did not answer" },
        consent: {
            icon: "lyrics",
            text: single ? "Ask lrclib.net for lyrics?" : "Lyrics come from lrclib.net. Looking them up sends each track's title, artist, album and length there, while this view is open."
        }
    })
    readonly property var notice: notices[phase] ?? null

    Subscription { active: root.reading; onAdjust: delta => Lyrics.readers += delta }
    Subscription { active: root.permitted; onAdjust: delta => Lyrics.permits += delta }

    ListView {
        id: verse

        anchors.fill: parent
        visible: !root.single && root.notice === null
        clip: true
        interactive: false
        model: root.lines
        currentIndex: Math.max(0, root.index)
        onCountChanged: Qt.callLater(centerCurrent)
        function centerCurrent(): void {
            if (count > 0)
                positionViewAtIndex(Math.max(0, root.index), ListView.Center);
        }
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
            keyboard: true
            Accessible.name: label
            label: root.single ? "Allow" : root.consentLabel
            highlighted: true
            onClicked: root.consent()
        }
    }
}
