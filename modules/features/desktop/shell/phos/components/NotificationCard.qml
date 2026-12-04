pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Notifications
import Quickshell.Widgets
import qs.theme
import qs.services

Box {
    id: root

    required property Notification notification
    property bool compact: false
    readonly property bool critical: notification?.urgency === NotificationUrgency.Critical
    readonly property var defaultAction: notification?.actions.find(action => action.identifier === "default") ?? null
    readonly property var buttons: notification?.actions.filter(action => action.identifier !== "default") ?? []

    signal dismissed

    implicitHeight: content.implicitHeight + 24
    radius: Theme.radius
    color: compact ? Theme.surfaceHigh : Theme.panel
    border.width: compact ? 0 : 1
    border.color: critical ? Theme.error : Qt.alpha(Theme.outline, 0.9)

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

    readonly property bool hovered: area.containsMouse

    RowLayout {
        id: content

        anchors.fill: parent
        anchors.margins: 12
        spacing: 12

        ClippingRectangle {
            Layout.alignment: Qt.AlignTop
            Layout.preferredWidth: 40
            Layout.preferredHeight: 40
            radius: 12
            color: Theme.surface

            IconImage {
                anchors.fill: parent
                anchors.margins: root.notification?.image ? 0 : 6
                source: root.notification?.image || Quickshell.iconPath(root.notification?.appIcon || root.notification?.desktopEntry || "", "dialog-information")
                asynchronous: true
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 3

            RowLayout {
                Layout.fillWidth: true

                Txt {
                    Layout.fillWidth: true
                    text: root.notification?.summary ?? ""
                    font.weight: Font.DemiBold
                }

                Txt {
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
                Layout.fillWidth: true
                visible: text !== ""
                text: root.notification?.body ?? ""
                textFormat: Text.StyledText
                wrapMode: Text.Wrap
                maximumLineCount: root.compact ? 2 : 4
                color: Theme.textMuted
                onLinkActivated: link => Qt.openUrlExternally(link)
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.topMargin: 4
                visible: root.buttons.length > 0
                spacing: 6

                Repeater {
                    model: root.buttons

                    Clickable {
                        id: action

                        required property NotificationAction modelData

                        Layout.fillWidth: true
                        implicitHeight: 30
                        restColor: Theme.surface
                        onClicked: {
                            modelData.invoke();
                            root.dismissed();
                        }

                        Txt {
                            anchors.centerIn: parent
                            text: action.modelData.text
                            font.pixelSize: Theme.fontSmall + 1
                            font.weight: Font.Medium
                        }
                    }
                }
            }
        }
    }
}
