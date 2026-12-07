pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components
import ".."

WidgetCard {
    id: root

    readonly property int visibleRows: 8

    implicitWidth: 300
    implicitHeight: column.implicitHeight + 24

    Component.onCompleted: Tailscale.readers++
    Component.onDestruction: Tailscale.readers--

    ColumnLayout {
        id: column
        anchors { fill: parent; margins: 12 }
        spacing: 8

        WidgetHeading {
            Layout.fillWidth: true
            icon: Tailscale.exitNode ? "vpn_key" : "hub"
            title: "Tailnet"
            detail: Tailscale.exitNode ? `Exit through ${Tailscale.exitNode.name}` : Tailscale.stateLabel
            badge: `${Tailscale.onlineCount}/${Tailscale.totalCount}`
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0

            Repeater {
                model: Tailscale.devices.slice(0, root.visibleRows)

                Clickable {
                    id: entry

                    required property var modelData
                    readonly property bool copiedHere: Tailscale.copied !== "" && Tailscale.copied === modelData.address

                    Layout.fillWidth: true
                    implicitHeight: 24
                    radius: Theme.radiusSmall
                    onClicked: Tailscale.copy(modelData.address)

                    RowLayout {
                        anchors { fill: parent; leftMargin: 4; rightMargin: 4 }
                        spacing: 8

                        StateMark { tone: entry.modelData.online ? "good" : "idle" }

                        Icon {
                            name: entry.modelData.icon
                            size: 14
                            color: entry.modelData.online ? Theme.text : Theme.textFaint
                        }

                        Txt {
                            Layout.fillWidth: true
                            text: entry.modelData.name
                            color: entry.modelData.online ? Theme.text : Theme.textMuted
                            font.pixelSize: Theme.fontSmall
                            font.weight: Font.DemiBold
                        }

                        Txt {
                            text: entry.copiedHere ? "Copied" : entry.modelData.online ? entry.modelData.address : Tailscale.presence(entry.modelData).replace("Last seen ", "")
                            color: entry.copiedHere ? Theme.accentInk : Theme.textFaint
                            font.pixelSize: Theme.fontSmall - 1
                        }
                    }
                }
            }
        }

        Txt {
            visible: Tailscale.totalCount > root.visibleRows
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            text: `and ${Tailscale.totalCount - root.visibleRows} more`
            color: Theme.textFaint
            font.pixelSize: Theme.fontSmall - 1
        }
    }
}
