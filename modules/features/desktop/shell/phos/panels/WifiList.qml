pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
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
        model: ScriptModel {
            values: Connectivity.networks.slice(0, 9)
        }

        DeviceRow {
            id: row

            required property var modelData
            readonly property bool secured: modelData.security !== WifiSecurityType.Open && modelData.security !== WifiSecurityType.Owe

            label: modelData.name
            icon: Connectivity.signalIcon(modelData.signalStrength)
            statusIcon: secured ? "lock" : ""
            detail: modelData.stateChanging ? "…" : ""
            highlighted: modelData.connected
            onClicked: {
                if (row.modelData.connected)
                    row.modelData.disconnect();
                else if (row.modelData.known || !row.secured)
                    row.modelData.connect();
                else
                    root.asking = row.modelData;
            }
        }
    }

    Field {
        Layout.fillWidth: true
        visible: root.asking !== null
        placeholder: `Password for ${root.asking?.name ?? ""}`
        secret: true
        onVisibleChanged: text = ""
        onAccepted: text => {
            root.asking.connectWithPsk(text);
            root.asking = null;
        }
    }
}
