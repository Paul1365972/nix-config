pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.services
import qs.theme

Box {
    id: root

    property var entry: null
    property var decoded: ({ id: "", text: "", summary: "" })

    readonly property real pixelRatio: QsWindow.window?.devicePixelRatio ?? 1
    readonly property bool crisp: Theme.borderWidth > 1
    readonly property bool pictured: entry?.picture !== undefined
    readonly property var passage: entry !== null && decoded.id === entry.id ? decoded : { text: entry?.title ?? "", summary: "" }
    readonly property int inset: 20
    readonly property int shownCharacters: 4000
    readonly property size nativeSize: pictured ? Qt.size(entry.pixels.width / pixelRatio, entry.pixels.height / pixelRatio) : Qt.size(1, 1)
    readonly property real fit: Math.max(0, Math.min(1, (width - 2 * inset) / nativeSize.width, (height - 2 * inset) / nativeSize.height))
    readonly property size frameSize: Qt.size(Math.round(nativeSize.width * fit), Math.round(nativeSize.height * fit))

    function summarize(text: string): string {
        const lines = text.split("\n").length;
        const characters = `${text.length} ${text.length === 1 ? "character" : "characters"}`;
        return lines > 1 ? `${lines} lines, ${characters}` : characters;
    }

    function decode(): void {
        if (entry === null || entry.picture !== undefined)
            return;
        const wanted = entry.id;
        reader.createObject(root, {
            command: ["cliphist", "decode", wanted],
            done: (exitCode, output) => {
                if (exitCode === 0 && root.entry?.id === wanted)
                    root.decoded = { id: wanted, text: output.slice(0, root.shownCharacters), summary: root.summarize(output) };
            }
        });
    }

    onEntryChanged: decode()

    radius: Theme.radius
    color: Theme.surface
    border.width: Theme.borderWidth
    border.color: crisp ? Theme.frame : Theme.outline

    Item {
        anchors.centerIn: parent
        visible: root.pictured
        width: root.frameSize.width
        height: root.frameSize.height

        Behavior on width { NumberAnimation { duration: Theme.durationFast; easing.type: Easing.OutCubic } }
        Behavior on height { NumberAnimation { duration: Theme.durationFast; easing.type: Easing.OutCubic } }

        Rectangle {
            visible: Theme.hardShadow > 0
            x: Theme.shadowDx
            y: Theme.shadowDy
            width: parent.width
            height: parent.height
            radius: Theme.radiusSmall
            color: Theme.shadowColor
        }

        ClippingRectangle {
            anchors.fill: parent
            radius: Theme.radiusSmall
            color: Theme.surfaceHigh
            border.width: root.crisp ? Theme.borderWidth : 1
            border.color: root.crisp ? Theme.frame : Theme.outline

            Image {
                anchors.fill: parent
                source: root.pictured && root.fit > 0 ? root.entry.picture : ""
                sourceSize: Qt.size(Math.round(root.frameSize.width * root.pixelRatio), Math.round(root.frameSize.height * root.pixelRatio))
                asynchronous: true
                opacity: status === Image.Ready ? 1 : 0

                Behavior on opacity { NumberAnimation { duration: Theme.durationFast; easing.type: Easing.OutCubic } }
            }
        }
    }

    Txt {
        visible: !root.pictured
        anchors { fill: parent; margins: 18; bottomMargin: 48 }
        text: root.passage.text
        verticalAlignment: Text.AlignTop
        wrapMode: Text.WrapAtWordBoundaryOrAnywhere
        lineHeight: 1.3
        font.pixelSize: Theme.fontBody + 1
    }

    Txt {
        visible: !root.pictured
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 18 }
        text: root.passage.summary
        color: Theme.textFaint
        font.pixelSize: Theme.fontSmall
    }

    Component {
        id: reader

        Command {}
    }
}
