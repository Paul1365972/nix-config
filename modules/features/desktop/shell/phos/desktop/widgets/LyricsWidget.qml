pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components
import ".."

WidgetCard {
    id: root

    readonly property bool staged: host.editMode
    readonly property bool single: face === "line"
    implicitWidth: single ? 460 : 340
    implicitHeight: single ? 52 : 214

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

        LyricsView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            single: root.single
            staged: root.staged
            reading: root.host.exposed
            lookup: root.options.lookup
            onConsent: Look.setWidgetOption(root.host.widgetId, "lookup", true)
        }
    }
}
