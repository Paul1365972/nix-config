import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.theme
import qs.services
import qs.components
import "../services/DisplayLayouts.js" as DisplayLayouts

PanelWindow {
    id: root

    readonly property var canvasNames: DisplayLayouts.canvases(Displays.outputs).map(output => output.name)
    readonly property ShellScreen stage: Quickshell.screens.find(candidate => candidate === Shell.focusedScreen && canvasNames.includes(candidate.name))
        ?? Quickshell.screens.find(candidate => canvasNames.includes(candidate.name))
        ?? null

    screen: stage
    visible: Displays.confirming && stage !== null
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: Theme.scrim
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "phos-overlay-displayConfirm"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    Connections {
        target: Displays
        function onReverted(): void {
            if (Shell.active !== "displays")
                Shell.toggle("displays", Shell.focusedScreen);
        }
    }

    MouseArea { anchors.fill: parent }

    Card {
        anchors.centerIn: parent
        width: 420
        height: layout.implicitHeight + 44
        focus: true
        Keys.onReturnPressed: Displays.keep()
        Keys.onEnterPressed: Displays.keep()
        Keys.onEscapePressed: Displays.revert()

        ColumnLayout {
            id: layout
            anchors { fill: parent; margins: 22 }
            spacing: 14

            Icon {
                Layout.alignment: Qt.AlignHCenter
                name: "desktop_windows"
                size: 36
                color: Theme.accentInk
            }

            Txt {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                text: "Keep these display settings?"
                font.pixelSize: Theme.fontTitle
                font.weight: Font.Bold
            }

            Txt {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                text: `Going back to the previous settings in ${Displays.secondsLeft} s`
                color: Theme.textMuted
            }

            Meter {
                Layout.fillWidth: true
                fraction: Displays.secondsLeft / Displays.confirmSeconds
                fill: Theme.accent
                glide: 1000
                curve: Easing.Linear
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Answer {
                    icon: "undo"
                    label: "Revert"
                    onClicked: Displays.revert()
                }

                Answer {
                    icon: "check"
                    label: "Keep"
                    highlighted: true
                    onClicked: Displays.keep()
                }
            }
        }
    }

    component Answer: Chip {
        Layout.fillWidth: true
        Layout.preferredWidth: 1
        implicitHeight: 40
        tactileShadow: Theme.hardShadow > 0
    }
}
