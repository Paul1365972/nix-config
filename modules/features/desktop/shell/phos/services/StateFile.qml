import QtQuick
import Quickshell
import Quickshell.Io

FileView {
    id: root

    required property string name
    property bool stored: true

    // Overlapping writes roll the adapter back to the earlier one, so changes are written once they settle.
    readonly property Timer saver: Timer {
        interval: 300
        onTriggered: root.writeAdapter()
    }

    path: stored ? `${Quickshell.env("HOME")}/.local/state/phos/${name}.json` : ""
    printErrors: false
    onAdapterUpdated: {
        if (stored)
            saver.restart();
    }
    Component.onDestruction: {
        if (saver.running)
            writeAdapter();
    }
}
