import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Polkit
import Quickshell.Wayland
import qs.theme
import qs.services
import qs.components

PanelWindow {
    id: root

    readonly property AuthFlow flow: agent.flow

    screen: Panels.focusedScreen
    visible: agent.isActive && flow !== null
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    exclusionMode: ExclusionMode.Ignore
    color: Theme.scrim
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "phos-polkit"
    WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    function submit(): void {
        const response = field.text;
        field.text = "";
        root.flow?.submit(response);
    }

    onVisibleChanged: {
        if (visible) {
            field.text = "";
            field.input.forceActiveFocus();
        }
    }

    PolkitAgent {
        id: agent
    }

    Box {
        anchors.centerIn: parent
        width: 440
        height: column.implicitHeight + 48
        radius: Theme.radiusLarge
        color: Theme.panel
        border.width: 1
        border.color: Qt.alpha(Theme.outline, 0.9)

        ColumnLayout {
            id: column

            anchors.fill: parent
            anchors.margins: 24
            spacing: 14

            Icon {
                Layout.alignment: Qt.AlignHCenter
                name: "admin_panel_settings"
                size: 44
                filled: true
                color: Theme.accent
            }

            Txt {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                text: "Authentication required"
                font.pixelSize: Theme.fontTitle + 2
                font.weight: Font.DemiBold
            }

            Txt {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                text: root.flow?.message ?? ""
                wrapMode: Text.Wrap
                color: Theme.textMuted
            }

            Field {
                id: field

                Layout.fillWidth: true
                icon: "key"
                secret: !(root.flow?.responseVisible ?? false)
                placeholder: root.flow?.inputPrompt || "Password"
                enabled: root.flow?.isResponseRequired ?? false
                onAccepted: text => root.submit()
                input.Keys.onEscapePressed: root.flow?.cancelAuthenticationRequest()
            }

            Txt {
                Layout.fillWidth: true
                visible: text !== ""
                text: root.flow?.supplementaryMessage ?? ""
                color: root.flow?.supplementaryIsError ? Theme.error : Theme.textMuted
                wrapMode: Text.Wrap
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Clickable {
                    Layout.fillWidth: true
                    implicitHeight: 42
                    restColor: Theme.surfaceHigh
                    onClicked: root.flow?.cancelAuthenticationRequest()

                    Txt {
                        anchors.centerIn: parent
                        text: "Cancel"
                        font.weight: Font.Medium
                    }
                }

                Clickable {
                    Layout.fillWidth: true
                    implicitHeight: 42
                    highlighted: true
                    enabled: root.flow?.isResponseRequired ?? false
                    onClicked: root.submit()

                    Txt {
                        anchors.centerIn: parent
                        text: "Authenticate"
                        color: Theme.onAccent
                        font.weight: Font.DemiBold
                    }
                }
            }
        }
    }
}
