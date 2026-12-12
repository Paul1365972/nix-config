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

    readonly property int cardWidth: Math.min(390, (stage?.width ?? 420) - 28)
    property ShellScreen pinned: Shell.focusedScreen
    readonly property ShellScreen stage: Quickshell.screens.includes(pinned) ? pinned : Shell.focusedScreen
    property int cards: 0

    screen: stage
    visible: stage !== null && (Notifications.popups.length > 0 || cards > 0) && !Shell.overlayOpen
    anchors { top: true; right: true }
    margins { top: 8; right: 10 }
    implicitWidth: cardWidth + Theme.hardShadow + 4
    implicitHeight: (stage?.height ?? 1000) - Theme.barExclusiveZone - 24
    color: "transparent"
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: 0
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "phos-notifications"
    mask: Region { item: hitbox }

    Connections {
        target: Notifications

        function onPopupsChanged(): void {
            if (root.cards === 0 && Notifications.popups.length > 0)
                root.pinned = Shell.focusedScreen;
        }
    }

    Item {
        id: hitbox
        width: root.cardWidth
        height: Math.min(list.contentHeight, list.height)
    }

    ListView {
        id: list
        width: root.cardWidth
        height: parent.height
        spacing: 8
        interactive: contentHeight > height
        boundsBehavior: Flickable.StopAtBounds
        model: Notifications.popupModel

        add: Transition {
            NumberAnimation { property: "x"; from: root.cardWidth + 20; to: 0; duration: Theme.durationSlow; easing.type: Theme.enterCurve; easing.overshoot: 0.9 }
            NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Theme.duration }
        }

        remove: Transition {
            NumberAnimation { property: "x"; to: root.cardWidth + 20; duration: Theme.duration; easing.type: Easing.InCubic }
            NumberAnimation { property: "opacity"; to: 0; duration: Theme.duration; easing.type: Easing.InCubic }
        }

        displaced: Transition {
            NumberAnimation { property: "y"; duration: Theme.duration; easing.type: Easing.OutCubic }
            NumberAnimation { property: "x"; to: 0; duration: Theme.duration; easing.type: Easing.OutCubic }
            NumberAnimation { property: "opacity"; to: 1; duration: Theme.duration }
        }

        delegate: NotificationCard {
            id: card

            required property Notification modelData

            width: root.cardWidth
            notification: modelData
            onDismissed: Notifications.dismissPopup(modelData)
            Component.onCompleted: root.cards++
            Component.onDestruction: root.cards--

            Timer {
                interval: card.modelData?.expireTimeout > 0 ? card.modelData.expireTimeout : 6000
                running: card.modelData !== null && !card.critical && !card.hovered && card.modelData.expireTimeout !== 0
                onTriggered: Notifications.dismissPopup(card.modelData)
            }
        }
    }
}
