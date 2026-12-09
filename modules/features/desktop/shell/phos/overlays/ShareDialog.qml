pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.theme
import qs.services
import qs.components
import "../services/ShareRequest.js" as ShareRequest

Scope {
    id: root

    readonly property var tabs: [
        { key: "monitors", label: "Monitors", icon: "desktop_windows" },
        { key: "windows", label: "Windows", icon: "select_window" },
        { key: "region", label: "Region", icon: "highlight_alt" }
    ]
    readonly property string choice: tab === "monitors" ? (monitor !== "" ? ShareRequest.screen(monitor) : "")
        : tab === "windows" ? (windowId !== "" ? ShareRequest.window(windowId) : "")
        : area !== null ? ShareRequest.region(area) : ""

    property ShellScreen home
    property string tab: "monitors"
    property string monitor: ""
    property string windowId: ""
    property var area: null
    property bool remember: ShareRequests.rememberByDefault
    property bool drawing: false

    function share(): void {
        if (choice !== "")
            ShareRequests.share(choice, remember);
    }

    Component.onCompleted: {
        const outputs = ShareRequests.outputs;
        home = Shell.focusedScreen;
        monitor = (outputs.find(output => output.name === home?.name) ?? outputs[0])?.name ?? "";
        overview.refresh();
    }

    OverviewData {
        id: overview
    }

    PanelWindow {
        screen: root.home
        visible: root.home !== null && !root.drawing
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        color: Theme.scrim
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "phos-overlay-share-picker"
        WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

        Shortcut {
            sequence: "Escape"
            onActivated: ShareRequests.cancel()
        }

        Shortcut {
            sequences: ["Return", "Enter"]
            onActivated: root.share()
        }

        Card {
            anchors.centerIn: parent
            width: Math.min(900, parent.width - 96)
            height: Math.min(620, parent.height - 96)

            ColumnLayout {
                anchors { fill: parent; margins: 22 }
                spacing: 16

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Icon {
                        name: "screen_share"
                        size: 26
                        filled: true
                        color: Theme.accentInk
                    }

                    Txt {
                        Layout.fillWidth: true
                        text: "Share your screen"
                        font.pixelSize: Theme.fontTitle + 2
                        font.weight: Font.DemiBold
                    }

                    Segmented {
                        options: root.tabs
                        currentKey: root.tab
                        onSelected: key => root.tab = key
                    }
                }

                Box {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: Theme.radius
                    color: Theme.surface
                    border.width: Theme.borderWidth > 1 ? Theme.borderWidth : 1
                    border.color: Theme.borderWidth > 1 ? Theme.frame : Theme.outline

                    Loader {
                        anchors { fill: parent; margins: 10 }
                        sourceComponent: root.tab === "monitors" ? monitorsTab : root.tab === "windows" ? windowsTab : regionTab
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Clickable {
                        implicitWidth: rememberRow.implicitWidth + 20
                        implicitHeight: 40
                        radius: Theme.radius
                        onClicked: root.remember = !root.remember

                        Row {
                            id: rememberRow
                            anchors.centerIn: parent
                            spacing: 8

                            Icon {
                                anchors.verticalCenter: parent.verticalCenter
                                name: root.remember ? "check_box" : "check_box_outline_blank"
                                filled: root.remember
                                color: root.remember ? Theme.accentInk : Theme.textMuted
                            }

                            Txt {
                                anchors.verticalCenter: parent.verticalCenter
                                text: "Let the app reuse this without asking"
                                color: Theme.textMuted
                            }
                        }
                    }

                    Item { Layout.fillWidth: true }

                    Clickable {
                        implicitWidth: 112
                        implicitHeight: 42
                        radius: Theme.radius
                        restColor: Theme.surfaceHigh
                        showBorder: Theme.borderWidth > 1
                        tactileShadow: Theme.hardShadow > 0
                        onClicked: ShareRequests.cancel()

                        Txt { anchors.centerIn: parent; text: "Cancel"; font.weight: Font.Medium }
                    }

                    Clickable {
                        implicitWidth: 112
                        implicitHeight: 42
                        radius: Theme.radius
                        highlighted: true
                        tactileShadow: Theme.hardShadow > 0
                        enabled: root.choice !== ""
                        opacity: enabled ? 1 : 0.45
                        onClicked: root.share()

                        Txt { anchors.centerIn: parent; text: "Share"; color: Theme.accentText; font.weight: Font.DemiBold }
                    }
                }
            }
        }
    }

    Variants {
        model: root.drawing ? Quickshell.screens.filter(screen => ShareRequests.outputs.some(output => output.name === screen.name)) : []

        ShareRegionDraw {
            required property ShellScreen modelData

            screen: modelData
            focused: modelData === root.home
            onDrawn: area => {
                root.area = area;
                root.drawing = false;
            }
            onAbandoned: root.drawing = false
        }
    }

    Component {
        id: monitorsTab

        Item {
            ShareMonitors {
                anchors.fill: parent
                visible: ShareRequests.outputs.length > 0
                outputs: ShareRequests.outputs
                windows: overview.windows
                chosen: root.monitor
                onPicked: name => root.monitor = name
                onConfirmed: name => {
                    root.monitor = name;
                    root.share();
                }
            }

            EmptyState {
                anchors.centerIn: parent
                visible: ShareRequests.outputs.length === 0
                icon: "desktop_access_disabled"
                title: "No monitors to share"
            }
        }
    }

    Component {
        id: windowsTab

        Item {
            ShareWindows {
                anchors.fill: parent
                visible: ShareRequests.windows.length > 0
                windows: ShareRequests.windows
                chosen: root.windowId
                onPicked: id => root.windowId = id
                onConfirmed: id => {
                    root.windowId = id;
                    root.share();
                }
            }

            EmptyState {
                anchors.centerIn: parent
                visible: ShareRequests.windows.length === 0
                icon: "web_asset_off"
                title: "No windows to share"
            }
        }
    }

    Component {
        id: regionTab

        ShareRegion {
            area: root.area
            outputs: ShareRequests.outputs
            windows: overview.windows
            onDraw: root.drawing = true
        }
    }
}
