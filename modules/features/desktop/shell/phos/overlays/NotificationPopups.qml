pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import Quickshell.Wayland
import qs.theme
import qs.services
import qs.components

PanelWindow {
    id: root

    screen: Panels.focusedScreen
    visible: Notifications.popups.length > 0 && !Panels.overlay
    anchors {
        top: true
        right: true
    }
    margins {
        top: 8
        right: 10
    }
    implicitWidth: 390
    implicitHeight: stack.implicitHeight + 24
    color: "transparent"
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: 0
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "phos-notifications"
    mask: Region {
        item: stack
    }

    Column {
        id: stack

        width: parent.width
        spacing: 8

        move: Transition {
            NumberAnimation {
                properties: "y"
                duration: Theme.duration
                easing.type: Easing.OutCubic
            }
        }

        Repeater {
            model: Notifications.popups

            NotificationCard {
                id: card

                required property Notification modelData

                width: stack.width
                notification: modelData
                onDismissed: Notifications.dismissPopup(modelData)
                x: shown ? 0 : width + 20
                opacity: shown ? 1 : 0

                property bool shown: false
                Component.onCompleted: shown = true

                Behavior on x {
                    NumberAnimation {
                        duration: Theme.durationSlow
                        easing.type: Easing.OutBack
                        easing.overshoot: 0.9
                    }
                }
                Behavior on opacity {
                    NumberAnimation {
                        duration: Theme.duration
                    }
                }

                Timer {
                    interval: card.modelData.expireTimeout > 0 ? card.modelData.expireTimeout : 6000
                    running: !card.critical && !card.hovered && card.modelData.expireTimeout !== 0
                    onTriggered: Notifications.dismissPopup(card.modelData)
                }
            }
        }
    }
}
