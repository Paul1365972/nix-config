pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components

Popout {
    id: root

    property var dropTarget: null

    readonly property int rowHeight: 44
    readonly property int visibleRows: 6
    readonly property bool scrolls: Tailscale.totalCount > visibleRows

    name: "tailscale"
    cardWidth: 400

    Component.onCompleted: Tailscale.watchers++
    Component.onDestruction: Tailscale.watchers--

    Plate {
        id: plate
        width: parent.width
        title: "Tailnet"
        subtitle: Tailscale.tailnetName

        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            PlateFigure {
                plate: plate
                text: `${Tailscale.onlineCount}/${Tailscale.totalCount}`
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0

                Txt {
                    Layout.fillWidth: true
                    text: "online"
                    color: plate.ink
                    font.weight: Font.Bold
                }

                Txt {
                    Layout.fillWidth: true
                    text: Tailscale.thisDevice?.address ?? ""
                    color: plate.inkMuted
                    font.pixelSize: Theme.fontSmall
                }
            }

            Stamp {
                Layout.rightMargin: 6
                text: Tailscale.exitNode ? "Exit node" : Tailscale.connected ? "Online" : "Offline"
                fill: Tailscale.connected ? Theme.accent : Theme.warning
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 6

            Icon {
                name: Tailscale.exitNode ? "vpn_key" : Tailscale.connected ? "hub" : "cloud_off"
                size: 18
                color: plate.ink
            }

            Txt {
                Layout.fillWidth: true
                text: Tailscale.exitNode ? `Exit through ${Tailscale.exitNode.name}` : Tailscale.stateLabel
                color: plate.ink
                font.weight: Font.DemiBold
            }

            PlateAction {
                visible: Tailscale.loginUrl !== ""
                ink: plate.ink
                icon: "open_in_new"
                label: "Log in"
                onClicked: Qt.openUrlExternally(Tailscale.loginUrl)
            }

            PlateAction {
                ink: plate.ink
                icon: "power_settings_new"
                label: Tailscale.connected ? "Disconnect" : "Connect"
                onClicked: Tailscale.toggle()
            }
        }
    }

    SectionTag {
        visible: Tailscale.totalCount > 0
        width: parent.width
        text: "Devices"
        detail: "Click copies the IP"
    }

    ListView {
        visible: Tailscale.totalCount > 0
        width: parent.width
        height: (root.scrolls ? root.visibleRows + 0.5 : Tailscale.totalCount) * root.rowHeight
        clip: true
        interactive: root.scrolls
        boundsBehavior: Flickable.StopAtBounds
        model: Tailscale.totalCount

        delegate: Clickable {
            id: entry

            required property int index
            readonly property var device: Tailscale.devices[index] ?? ({})
            readonly property bool copiedHere: Tailscale.copied !== "" && [device.address, device.dnsName].includes(Tailscale.copied)

            width: ListView.view.width
            height: root.rowHeight
            radius: Theme.radiusSmall
            highlighted: root.dropTarget?.id === device.id
            highlightColor: Theme.surfaceHigh
            onClicked: Tailscale.copy(device.address ?? "")

            RowLayout {
                anchors { fill: parent; leftMargin: 8; rightMargin: 4 }
                spacing: 10

                StateMark { tone: entry.device.online ? "good" : "idle" }

                Icon {
                    name: entry.device.icon ?? "devices"
                    size: 18
                    color: entry.device.online ? Theme.text : Theme.textFaint
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 0

                    Txt {
                        Layout.fillWidth: true
                        text: entry.device.self ? `${entry.device.name} (this device)` : (entry.device.name ?? "")
                        color: entry.device.online ? Theme.text : Theme.textMuted
                        font.weight: Font.DemiBold
                    }

                    Txt {
                        Layout.fillWidth: true
                        text: entry.copiedHere ? `Copied ${Tailscale.copied}` : Tailscale.presence(entry.device)
                        color: entry.copiedHere ? Theme.accentInk : Theme.textFaint
                        font.pixelSize: Theme.fontSmall
                    }
                }

                Icon {
                    visible: Boolean(entry.device.exitNode)
                    name: "vpn_key"
                    size: 16
                    color: Theme.accentInk
                }

                RowAction {
                    visible: Boolean(entry.device.receivesFiles)
                    icon: "send"
                    onClicked: root.dropTarget = entry.device
                }

                RowAction {
                    icon: "alternate_email"
                    onClicked: Tailscale.copy(entry.device.dnsName ?? "")
                }
            }
        }
    }

    SectionTag {
        visible: Tailscale.exitNodeOptions.length > 0
        width: parent.width
        text: "Exit node"
        detail: Tailscale.exitNode?.name ?? "Direct"
    }

    Flow {
        visible: Tailscale.exitNodeOptions.length > 0
        width: parent.width
        spacing: 6

        Chip {
            icon: "block"
            label: "None"
            highlighted: Tailscale.exitNode === null
            onClicked: Tailscale.setExitNode(null)
        }

        Repeater {
            model: Tailscale.exitNodeOptions

            Chip {
                required property var modelData

                icon: "vpn_key"
                label: modelData.name
                highlighted: modelData.exitNode
                enabled: modelData.online || modelData.exitNode
                onClicked: Tailscale.setExitNode(modelData)
            }
        }
    }

    SectionTag {
        visible: Tailscale.totalCount > 0
        width: parent.width
        text: "Taildrop"
        detail: Tailscale.taildropNotice
    }

    RowLayout {
        visible: Tailscale.totalCount > 0 && root.dropTarget === null
        width: parent.width
        spacing: 8

        Chip {
            icon: "download"
            label: "Receive files"
            onClicked: Tailscale.receiveFiles()
        }

        Txt {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignRight
            text: "Send with a device's arrow"
            color: Theme.textFaint
            font.pixelSize: Theme.fontSmall
        }
    }

    RowLayout {
        visible: root.dropTarget !== null
        width: parent.width
        spacing: 4

        Field {
            Layout.fillWidth: true
            implicitHeight: 38
            icon: "upload_file"
            placeholder: `Path to send to ${root.dropTarget?.name ?? ""}`
            onVisibleChanged: text = ""
            onAccepted: text => {
                Tailscale.sendFiles(root.dropTarget, [text]);
                root.dropTarget = null;
            }
        }

        IconButton {
            icon: "folder_open"
            onClicked: {
                Tailscale.chooseFiles(root.dropTarget);
                root.dropTarget = null;
            }
        }

        IconButton {
            icon: "close"
            onClicked: root.dropTarget = null
        }
    }

    EmptyState {
        visible: Tailscale.totalCount === 0
        width: parent.width
        icon: "cloud_off"
        detail: "The Tailscale daemon does not answer."
    }

    component RowAction: IconButton {
        implicitWidth: 28
        implicitHeight: 28
        iconSize: 16
        iconColor: Theme.textMuted
    }
}
