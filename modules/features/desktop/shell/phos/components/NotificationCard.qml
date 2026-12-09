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
    readonly property bool hovered: area.containsMouse
    readonly property var defaultAction: notification?.actions.find(action => action.identifier === "default") ?? null
    readonly property var buttons: notification?.actions.filter(action => action.identifier !== "default") ?? []
    readonly property string oneTimeCode: NotificationText.oneTimeCode(notification?.summary ?? "", notification?.body ?? "")
    readonly property bool codeCopied: oneTimeCode !== "" && Notifications.copied === oneTimeCode
    readonly property string appIcon: Quickshell.iconPath(notification?.appIcon || notification?.desktopEntry || "", true)
    readonly property bool pictured: (notification?.image ?? "") !== "" || appIcon !== ""

    signal dismissed

    implicitHeight: content.implicitHeight + 24
    elevated: !compact
    radius: Theme.radius
    color: compact ? Theme.surfaceHigh : Theme.panel
    border.width: compact ? 0 : Math.max(1, Theme.borderWidth)
    border.color: critical ? Theme.error : Theme.frame

    MouseArea {
        id: area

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
            Layout.alignment: Qt.AlignTop
            Layout.preferredWidth: 40
            Layout.preferredHeight: 40
            radius: Theme.radiusSmall
            color: root.compact ? Theme.surface : Theme.surfaceHigh

            IconImage {
                id: iconImage
                anchors.fill: parent
                anchors.margins: root.notification?.image ? 0 : 6
                source: root.notification?.image || root.appIcon || Quickshell.iconPath("dialog-information", true)
                asynchronous: true
                visible: status === Image.Ready
            }

            Icon {
                anchors.centerIn: parent
                visible: iconImage.status !== Image.Ready
                name: root.critical ? "priority_high" : "notifications"
                size: 20
                color: root.critical ? Theme.error : Theme.accentInk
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
                    visible: !root.pictured && text !== ""
                    Layout.maximumWidth: 110
                    text: root.notification?.appName ?? ""
                    color: Theme.textFaint
                    font.pixelSize: Theme.fontSmall
                }

                IconButton {
                    implicitWidth: 24
                    implicitHeight: 24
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

            RowLayout {
                Layout.fillWidth: true
                Layout.topMargin: 6
                visible: root.oneTimeCode !== "" || root.buttons.length > 0
                spacing: 6

                Action {
                    visible: root.oneTimeCode !== ""
                    Layout.fillWidth: false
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
        Layout.fillWidth: true
        implicitHeight: 30
        radius: Theme.radiusSmall
        restColor: root.compact ? Theme.surface : Theme.surfaceHigh
        showBorder: true
        tactileShadow: !root.compact && Theme.hardShadow > 0
    }
}
