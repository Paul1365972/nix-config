import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.theme
import qs.services

PanelWindow {
    id: dock

    readonly property bool enabledForRice: Boolean(Theme.rice.dock)
    readonly property int dockWidth: 660
    readonly property int dockHeight: 68
    readonly property var screenRect: ({
        x: Math.round(((screen?.width ?? 1600) - content.implicitWidth) / 2),
        y: (screen?.height ?? 1000) - dockHeight - 6,
        width: Math.max(320, content.implicitWidth),
        height: dockHeight + 6
    })
    readonly property bool covered: Occlusion.covered(screen, screenRect)

    property bool peeking: false
    readonly property bool shown: enabledForRice && !Theme.switching && (!covered || peeking || Shell.isOpen("media", screen))

    visible: enabledForRice
    anchors { bottom: true }
    implicitWidth: dockWidth
    implicitHeight: dockHeight
    exclusionMode: ExclusionMode.Ignore
    exclusiveZone: 0
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "phos-dock"

    mask: Region {
        item: dock.shown ? visibleHitbox : peekStrip
    }

    Item {
        id: peekStrip
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        height: 4

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            onEntered: {
                hideTimer.stop();
                if (!dock.shown)
                    peekTimer.restart();
            }
            onExited: peekTimer.stop()
        }
    }

    Item {
        id: visibleHitbox
        x: Math.round((parent.width - content.width) / 2)
        y: 4
        width: content.width
        height: content.height + 10
    }

    Timer {
        id: peekTimer
        interval: 150
        onTriggered: dock.peeking = true
    }

    Timer {
        id: hideTimer
        interval: 450
        onTriggered: dock.peeking = false
    }

    Item {
        id: carrier
        anchors.horizontalCenter: parent.horizontalCenter
        y: dock.shown ? 6 : dock.dockHeight + 8
        width: content.implicitWidth
        height: content.implicitHeight
        opacity: Theme.switching ? 0 : (dock.shown ? 1 : 0)

        Behavior on y { NumberAnimation { duration: Theme.switching ? 0 : 220; easing.type: Easing.OutCubic } }
        Behavior on opacity { NumberAnimation { duration: Theme.switching ? 90 : 180; easing.type: Easing.OutCubic } }

        HoverHandler {
            onHoveredChanged: {
                if (hovered) {
                    hideTimer.stop();
                } else if (dock.peeking) {
                    hideTimer.restart();
                }
            }
        }

        DockContent {
            id: content
            screen: dock.screen
        }
    }
}
