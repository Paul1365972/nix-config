pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Notifications
import Quickshell.Widgets
import qs.theme
import qs.services
import "../services/NotificationText.js" as NotificationText

Card {
    id: root

    required property Notification notification
    property bool compact: false
    readonly property bool critical: notification?.urgency === NotificationUrgency.Critical
    readonly property bool hovered: hover.hovered
    HoverHandler { id: hover }
    readonly property var defaultAction: notification?.actions.find(action => action.identifier === "default") ?? null
    readonly property var buttons: notification?.actions.filter(action => action.identifier !== "default") ?? []
    readonly property string oneTimeCode: NotificationText.oneTimeCode(notification?.summary ?? "", notification?.body ?? "")
    readonly property bool codeCopied: oneTimeCode !== "" && Notifications.copied === oneTimeCode
    readonly property string appIcon: Quickshell.iconPath(notification?.appIcon || notification?.desktopEntry || "", true)
    readonly property bool pictured: Boolean(notification?.image)

    signal dismissed

    implicitHeight: content.implicitHeight + 24
    elevated: !compact
    radius: Theme.radius
    color: compact ? Theme.surfaceHigh : Theme.panel
    border.width: compact ? 0 : Math.max(1, Theme.borderWidth)
    border.color: critical ? Theme.error : Theme.frame

    Clickable {
        id: area
        keyboard: root.defaultAction !== null
        radius: root.radius
        Accessible.name: root.notification?.summary ?? ""

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: root.defaultAction ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: {
            root.defaultAction?.invoke();
            if (root.defaultAction)
                root.dismissed();
        }
    }

    RowLayout {
        id: content

        anchors { left: parent.left; right: parent.right; top: parent.top; margins: 12 }
        spacing: 12

        ClippingRectangle {
            visible: !root.compact || root.pictured
            Layout.alignment: Qt.AlignTop
            Layout.preferredWidth: root.pictured ? 68 : 34
            Layout.preferredHeight: Layout.preferredWidth
            radius: Theme.radiusSmall
            color: root.compact ? Theme.surface : Theme.surfaceHigh

            AppIcon {
                anchors.fill: parent
                anchors.margins: root.notification?.image ? 0 : 6
                size: root.pictured ? 68 : 22
                icon: root.notification?.image || root.appIcon
                fallback: root.critical ? "priority_high" : "notifications"
                fallbackColor: root.critical ? Theme.error : Theme.accentInk
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 3

            RowLayout {
                Layout.fillWidth: true
                spacing: 6

                Txt {
                    Layout.fillWidth: true
                    text: root.notification?.summary ?? ""
                    font.weight: Font.DemiBold
                }

                Txt {
                    visible: !root.compact && text !== ""
                    Layout.maximumWidth: 110
                    text: root.notification?.appName ?? ""
                    color: Theme.textFaint
                    font.pixelSize: Theme.fontSmall
                }

                IconButton {
                    implicitWidth: 24
                    implicitHeight: 24
                    keyboard: true
                    Accessible.name: "Dismiss notification"
                    icon: "close"
                    iconSize: 16
                    onClicked: root.notification?.dismiss()
                }
            }

            Txt {
                id: body

                Layout.fillWidth: true
                visible: text !== ""
                text: NotificationText.linked(root.notification?.body ?? "")
                textFormat: Text.StyledText
                wrapMode: Text.Wrap
                maximumLineCount: root.compact ? 2 : 4
                color: Theme.textMuted
                linkColor: Theme.accentInk
                onLinkActivated: link => Notifications.open(link)

                HoverHandler {
                    enabled: body.hoveredLink !== ""
                    cursorShape: Qt.PointingHandCursor
                }
            }

            Flow {
                id: actions
                Layout.fillWidth: true
                Layout.preferredWidth: 0
                Layout.topMargin: 6
                visible: root.oneTimeCode !== "" || root.buttons.length > 0
                spacing: 6

                Action {
                    visible: root.oneTimeCode !== ""
                    icon: root.codeCopied ? "check" : "content_copy"
                    label: root.codeCopied ? "Copied" : `Copy ${root.oneTimeCode}`
                    onClicked: Notifications.copy(root.oneTimeCode)
                }

                Repeater {
                    model: root.buttons

                    Action {
                        required property NotificationAction modelData

                        label: modelData.text
                        onClicked: {
                            modelData.invoke();
                            root.dismissed();
                        }
                    }
                }
            }
        }
    }

    component Action: Chip {
        keyboard: true
        Accessible.name: label
        width: Math.min(implicitWidth, parent.width)
        implicitHeight: 30
        radius: Theme.radiusSmall
        restColor: root.compact ? Theme.surface : Theme.surfaceHigh
        showBorder: true
        tactileShadow: !root.compact && Theme.hardShadow > 0
    }
}
