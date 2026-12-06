pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components

RowLayout {
    id: root

    readonly property var moduleInfo: ({
        launcher: { label: "Launcher", icon: "apps" },
        hub: { label: "Hub", icon: "dashboard" },
        workspaces: { label: "Workspaces", icon: "grid_view" },
        workspaceLabel: { label: "Workspace name", icon: "label" },
        title: { label: "Window title", icon: "title" },
        voice: { label: "Voice", icon: "headset_mic" },
        clock: { label: "Clock", icon: "schedule" },
        weather: { label: "Weather", icon: "partly_cloudy_day" },
        media: { label: "Media", icon: "music_note" },
        tray: { label: "Tray", icon: "extension" },
        status: { label: "Status", icon: "tune" },
        battery: { label: "Battery", icon: "battery_full" },
        metrics: { label: "Metrics", icon: "monitoring" },
        power: { label: "Power", icon: "power_settings_new" }
    })
    readonly property var moduleIds: {
        const zones = Theme.rice.zones ?? {};
        return ["start", "before", "center", "after", "end"].flatMap(zone => zones[zone] ?? []);
    }

    spacing: 20

    ColumnLayout {
        Layout.alignment: Qt.AlignTop
        Layout.preferredWidth: 320
        Layout.maximumWidth: 320
        spacing: 10

        SectionTag { Layout.fillWidth: true; text: "Bar edge" }

        Segmented {
            Layout.fillWidth: true
            Layout.preferredHeight: 36
            options: [
                { key: "auto", label: "Auto", icon: "auto_awesome" },
                { key: "top", label: "Top", icon: "vertical_align_top" },
                { key: "bottom", label: "Bottom", icon: "vertical_align_bottom" }
            ]
            currentKey: Settings.barEdge
            onSelected: key => Settings.barEdge = key
        }

        Txt {
            Layout.fillWidth: true
            text: `Auto follows ${Theme.rice.name}, which keeps its bar at the ${Theme.rice.barBottom ? "bottom" : "top"}`
            color: Theme.textFaint
            font.pixelSize: Theme.fontSmall
        }
    }

    Rectangle {
        Layout.fillHeight: true
        implicitWidth: 1
        color: Qt.alpha(Theme.text, 0.14)
    }

    ColumnLayout {
        Layout.fillWidth: true
        Layout.fillHeight: true
        spacing: 10

        SectionTag { Layout.fillWidth: true; text: "Modules" }

        Flow {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 8
            clip: true

            Repeater {
                model: root.moduleIds

                Clickable {
                    id: chip

                    required property string modelData
                    readonly property var info: root.moduleInfo[modelData] ?? { label: modelData, icon: "extension" }
                    readonly property bool shown: !Settings.isBarModuleHidden(modelData)

                    width: chipRow.implicitWidth + 22
                    height: 34
                    restColor: Theme.surfaceHigh
                    showBorder: Theme.borderWidth > 1
                    onClicked: Settings.toggleBarModule(modelData)

                    Row {
                        id: chipRow
                        anchors.centerIn: parent
                        spacing: 7

                        Icon {
                            anchors.verticalCenter: parent.verticalCenter
                            name: chip.info.icon
                            size: 16
                            color: chip.shown ? Theme.text : Theme.textFaint
                        }

                        Txt {
                            anchors.verticalCenter: parent.verticalCenter
                            text: chip.info.label
                            color: chip.shown ? Theme.text : Theme.textFaint
                            font.pixelSize: Theme.fontSmall
                            font.weight: Font.DemiBold
                            font.strikeout: !chip.shown
                        }

                        Rectangle {
                            anchors.verticalCenter: parent.verticalCenter
                            width: 16
                            height: 16
                            radius: 8
                            color: chip.shown ? Theme.accent : "transparent"
                            border.width: chip.shown ? 0 : 1.5
                            border.color: Theme.textFaint

                            Icon {
                                anchors.centerIn: parent
                                visible: chip.shown
                                name: "check"
                                size: 12
                                color: Theme.accentText
                            }
                        }
                    }
                }
            }
        }
    }
}
