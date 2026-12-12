import QtQuick
import qs.theme
import qs.services

Item {
    id: root

    readonly property bool skipped: Settings.isGreeter || Theme.reducedMotion

    visible: !skipped

    Component.onCompleted: {
        if (!skipped)
            sweep.start();
    }

    Panel {
        id: backgroundPanel
        color: Theme.background
    }

    Panel {
        id: secondaryPanel
        color: Theme.secondary
    }

    Panel {
        id: accentPanel
        color: Theme.accent
    }

    ParallelAnimation {
        id: sweep
        onFinished: root.visible = false

        Wipe { target: accentPanel }

        SequentialAnimation {
            PauseAnimation { duration: 60 }
            Wipe { target: secondaryPanel }
        }

        SequentialAnimation {
            PauseAnimation { duration: 120 }
            Wipe { target: backgroundPanel }
        }
    }

    component Panel: Rectangle {
        property real travel: 0

        y: -Math.ceil((height + edge.height) * travel)
        width: parent.width
        height: parent.height

        Rectangle {
            id: edge
            anchors { left: parent.left; right: parent.right; top: parent.bottom }
            height: Theme.borderWidth > 1 ? 4 : 0
            color: Theme.frame
        }
    }

    component Wipe: NumberAnimation {
        property: "travel"
        from: 0
        to: 1
        duration: 220
        easing.type: Easing.InOutCubic
    }
}
