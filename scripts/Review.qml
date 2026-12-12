pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.components
import qs.panels
import qs.services
import qs.theme

ShellRoot {
    PanelWindow {
        id: window

        readonly property string directory: Quickshell.env("PHOS_REVIEW")
        implicitWidth: sheet.width
        implicitHeight: sheet.height

        function capture(index: int): void {
            if (index === Look.builtIn.length) {
                Qt.quit();
                return;
            }
            const preset = Look.builtIn[index];
            Look.applyPreset(preset.id);
            if (!sheet.grabToImage(result => {
                if (!result.saveToFile(window.directory + "/" + preset.id + ".png")) {
                    Qt.quit();
                    return;
                }
                window.capture(index + 1);
            }))
                Qt.quit();
        }

        Component.onCompleted: {
            Look.beginEdit();
            if (!Look.reduceMotion)
                Look.toggleMotion();
            Qt.callLater(capture, 0);
        }

        Rectangle {
            id: sheet
            width: 480
            height: 410
            color: Theme.background

            ColumnLayout {
                anchors { fill: parent; margins: 24 }
                spacing: 16

                Txt {
                    text: Theme.look.name
                    font.pixelSize: Theme.fontHeadline
                    font.weight: Font.Bold
                }

                RowLayout {
                    spacing: 12
                    ToggleTile { label: "Wi-Fi"; detail: "Studio"; icon: "wifi"; active: true; expandable: true }
                    ToggleTile { label: "Bluetooth"; detail: "Off"; icon: "bluetooth"; expandable: true }
                }

                DeviceRow {
                    icon: "headphones"
                    label: "Headphones"
                    detail: "Connected"
                    highlighted: true
                }

                TrackSlider { Layout.fillWidth: true; label: "Brightness"; value: 0.38 }
                OsdCard { Layout.alignment: Qt.AlignHCenter; icon: "volume_up"; level: 0.68 }
                OsdCard { Layout.alignment: Qt.AlignHCenter; icon: "mic_off"; level: 0; muted: true; note: "Muted on Discord" }
            }
        }
    }
}
