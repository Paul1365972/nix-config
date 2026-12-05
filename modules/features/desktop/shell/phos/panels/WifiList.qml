pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Networking
import qs.theme
import qs.services
import qs.components

ColumnLayout {
    id: root

    property var asking: null

    spacing: 4
    Binding {
        target: Connectivity.wifi
        property: "scannerEnabled"
        value: true
        when: Connectivity.wifi !== null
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

            DeviceRow {
                label: entry.modelData.name
                icon: Connectivity.signalIcon(entry.modelData.signalStrength)
                statusIcon: entry.secured ? "lock" : ""
                detail: entry.modelData.stateChanging ? "…" : ""
                highlighted: entry.modelData.connected
                onClicked: {
                    if (entry.modelData.connected)
                        entry.modelData.disconnect();
                    else if (entry.modelData.known || !entry.secured)
                        entry.modelData.connect();
                    else
                        root.asking = entry.modelData;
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
