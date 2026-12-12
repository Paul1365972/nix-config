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
        text: !Connectivity.wifi ? "No Wi-Fi adapter" : Connectivity.enabled ? "Looking for networks…" : "Wi-Fi is off"
        color: Theme.textMuted
    }

    Repeater {
        model: ScriptModel { values: Connectivity.networks }

        ColumnLayout {
            id: row

            required property var modelData
            readonly property bool secured: modelData.security !== WifiSecurityType.Open && modelData.security !== WifiSecurityType.Owe
            readonly property bool personal: [WifiSecurityType.Sae, WifiSecurityType.Wpa2Psk, WifiSecurityType.WpaPsk].includes(modelData.security)
            property string failure: ""

            Layout.fillWidth: true
            spacing: 4

            Connections {
                target: row.modelData
                function onConnectionFailed(reason): void {
                    row.failure = reason === ConnectionFailReason.WifiNetworkLost ? "Network disappeared. Check the signal."
                        : reason === ConnectionFailReason.NoSecrets || reason === ConnectionFailReason.WifiAuthTimeout
                            ? "Couldn’t sign in. Check the password." : "Couldn't connect. Try again."
                }
                function onConnectedChanged(): void {
                    if (row.modelData.connected)
                        row.failure = "";
                }
            }

            DeviceRow {
                id: network
                label: row.modelData.name
                icon: Connectivity.signalIcon(row.modelData.signalStrength)
                statusIcon: row.secured ? "lock" : ""
                detail: row.modelData.stateChanging ? "Changing…" : row.modelData.connected ? "Connected" : ""
                highlighted: row.modelData.connected
                enabled: !row.modelData.stateChanging
                onClicked: {
                    const ask = row.secured && (!row.modelData.known || row.failure !== "");
                    row.failure = "";
                    if (row.modelData.connected) {
                        root.asking = null;
                        row.modelData.disconnect();
                    } else if (ask && !row.personal) {
                        root.asking = null;
                        row.failure = "Set up this network in NetworkManager.";
                    } else if (ask) {
                        root.asking = root.asking === row.modelData ? null : row.modelData;
                    } else {
                        root.asking = null;
                        row.modelData.connect();
                    }
                }
            }

            Txt {
                Layout.fillWidth: true
                visible: text !== ""
                text: row.failure
                color: Theme.error
                wrapMode: Text.Wrap
                font.pixelSize: Theme.fontSmall
            }

            Loader {
                Layout.fillWidth: true
                active: root.asking === row.modelData
                visible: active
                onLoaded: item.input.forceActiveFocus(Qt.TabFocusReason)
                sourceComponent: Field {
                    placeholder: "Password for " + row.modelData.name
                    secret: true
                    Keys.onEscapePressed: {
                        network.forceActiveFocus();
                        root.asking = null;
                    }
                    onAccepted: text => {
                        network.forceActiveFocus();
                        row.modelData.connectWithPsk(text);
                        root.asking = null;
                    }
                }
            }
        }
    }
}
