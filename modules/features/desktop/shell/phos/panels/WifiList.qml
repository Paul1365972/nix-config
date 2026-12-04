pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Networking
import qs.theme
import qs.services
import qs.components

ColumnLayout {
    id: root

    property bool scanning: false
    property var asking: null

    spacing: 4
    onScanningChanged: {
        Connectivity.scan(scanning);
        if (!scanning)
            asking = null;
    }

    Txt {
        visible: Connectivity.networks.length === 0
        text: Connectivity.enabled ? "Looking for networks…" : "Wi-Fi is off"
        color: Theme.textMuted
    }

    Repeater {
        model: Connectivity.networks.slice(0, 9)

        ColumnLayout {
            id: entry

            required property var modelData
            readonly property bool secured: modelData.security !== WifiSecurityType.Open && modelData.security !== WifiSecurityType.Owe

            Layout.fillWidth: true
            spacing: 4

            Clickable {
                Layout.fillWidth: true
                implicitHeight: 44
                radius: Theme.radiusSmall
                highlighted: entry.modelData.connected
                highlightColor: Theme.surfaceHigh
                onClicked: {
                    if (entry.modelData.connected)
                        entry.modelData.disconnect();
                    else if (entry.modelData.known || !entry.secured)
                        entry.modelData.connect();
                    else
                        root.asking = entry.modelData;
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12
                    spacing: 10

                    Icon {
                        name: entry.modelData.signalStrength > 0.75 ? "signal_wifi_4_bar" : entry.modelData.signalStrength > 0.5 ? "network_wifi_3_bar" : entry.modelData.signalStrength > 0.25 ? "network_wifi_2_bar" : "network_wifi_1_bar"
                        size: 18
                        color: entry.modelData.connected ? Theme.accent : Theme.text
                    }

                    Txt {
                        Layout.fillWidth: true
                        text: entry.modelData.name
                        font.weight: entry.modelData.connected ? Font.DemiBold : Font.Normal
                    }

                    Icon {
                        visible: entry.secured
                        name: "lock"
                        size: 15
                        color: Theme.textFaint
                    }

                    Txt {
                        visible: entry.modelData.stateChanging
                        text: "…"
                        color: Theme.textMuted
                    }
                }
            }

            Field {
                Layout.fillWidth: true
                visible: root.asking === entry.modelData
                placeholder: "Password"
                secret: true
                onVisibleChanged: text = ""
                onAccepted: text => {
                    entry.modelData.connectWithPsk(text);
                    root.asking = null;
                }
            }
        }
    }
}
