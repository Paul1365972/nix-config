import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Services.Polkit
import Quickshell.Wayland
import qs.theme
import qs.services
import qs.components

PanelWindow {
    id: root

    readonly property AuthFlow flow: agent.flow
    readonly property bool answering: flow?.isResponseRequired ?? false
    readonly property bool verifying: submitted && !answering
    readonly property bool rejected: answering && (flow?.failed ?? false)
    readonly property string supplement: flow?.supplementaryMessage ?? ""
    property bool submitted: false
    property string elevatedCommand: ""

    screen: Shell.focusedScreen
    visible: agent.isActive && flow !== null
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: Theme.scrim
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "phos-polkit"
    WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    function submit(): void {
        if (!answering)
            return;
        const response = field.text;
        field.text = "";
        submitted = true;
        flow.submit(response);
    }

    function cancel(): void {
        flow?.cancelAuthenticationRequest();
    }

    function focusField(): void {
        if (answering)
            field.input.forceActiveFocus();
    }

    onFlowChanged: {
        field.text = "";
        submitted = false;
        elevatedCommand = "";
        if (flow?.actionId === "org.freedesktop.systemd1.manage-units" && /\brun-p\d+-i\d+\.service\b/.test(flow?.message ?? ""))
            commandQuery.running = true;
        focusField();
    }

    onVisibleChanged: focusField()

    PolkitAgent { id: agent }

    Connections {
        target: root.flow

        function onIsResponseRequiredChanged(): void {
            root.focusField();
        }

        function onAuthenticationFailed(): void {
            if (Theme.animate)
                shake.restart();
        }
    }

    Process {
        id: commandQuery
        command: [
            "sh", "-c",
            "pid=$(pgrep --newest --euid \"$USER\" --exact run0) || exit 0; " +
            "read -r age cmd <<EOF\n$(ps -o etimes=,args= -p \"$pid\")\nEOF\n" +
            "[ -n \"$age\" ] && [ \"$age\" -le 3 ] && printf '%s\\n' \"$cmd\""
        ]
        stdout: StdioCollector {
            onStreamFinished: root.elevatedCommand = text.trim()
        }
    }

    Shortcut {
        sequence: "Escape"
        onActivated: root.cancel()
    }

    Card {
        id: card

        property real shakeOffset: 0

        anchors.centerIn: parent
        width: 440
        height: column.implicitHeight + 48
        transform: Translate { x: card.shakeOffset }

        SequentialAnimation {
            id: shake

            NumberAnimation { target: card; property: "shakeOffset"; to: -14; duration: 45; easing.type: Easing.OutQuad }
            NumberAnimation { target: card; property: "shakeOffset"; to: 12; duration: 60; easing.type: Easing.InOutQuad }
            NumberAnimation { target: card; property: "shakeOffset"; to: -8; duration: 55; easing.type: Easing.InOutQuad }
            NumberAnimation { target: card; property: "shakeOffset"; to: 5; duration: 50; easing.type: Easing.InOutQuad }
            NumberAnimation { target: card; property: "shakeOffset"; to: 0; duration: 45; easing.type: Easing.OutQuad }
        }

        ColumnLayout {
            id: column
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: 24 }
            spacing: 14

            Icon {
                Layout.alignment: Qt.AlignHCenter
                name: "admin_panel_settings"
                size: 44
                filled: true
                color: Theme.accentInk
            }

            Txt {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                text: root.flow?.message ?? ""
                wrapMode: Text.Wrap
                font.pixelSize: Theme.fontTitle
                font.weight: Font.DemiBold
            }

            Box {
                visible: root.elevatedCommand !== ""
                Layout.fillWidth: true
                implicitHeight: commandText.implicitHeight + 16
                radius: Theme.radiusSmall
                color: Theme.surfaceHigh
                border.width: Theme.borderWidth > 1 ? 1 : 0
                border.color: Theme.outline

                Txt {
                    id: commandText
                    anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter; margins: 10 }
                    text: root.elevatedCommand
                    wrapMode: Text.WrapAnywhere
                    maximumLineCount: 3
                    font.family: Theme.monoFamily
                    font.pixelSize: Theme.fontSmall + 1
                }
            }

            Txt {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                text: root.flow?.actionId ?? ""
                color: Theme.textFaint
                font.pixelSize: Theme.fontSmall
            }

            Field {
                id: field
                Layout.fillWidth: true
                icon: "key"
                secret: !(root.flow?.responseVisible ?? false)
                placeholder: root.flow?.inputPrompt || "Password"
                enabled: root.answering
                border.width: root.rejected || input.activeFocus ? 2 : Math.max(1, Theme.borderWidth)
                border.color: root.rejected ? Theme.error : input.activeFocus ? Theme.accentInk : Theme.outline
                onAccepted: root.submit()
            }

            Txt {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                text: root.verifying ? "Checking…" : root.supplement !== "" ? root.supplement : root.rejected ? "Wrong password, try again" : ""
                color: (root.supplement !== "" ? root.flow?.supplementaryIsError : root.rejected) ? Theme.error : Theme.textMuted
                font.weight: root.rejected ? Font.Bold : Font.Normal
                wrapMode: Text.Wrap
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Clickable {
                    Layout.fillWidth: true
                    implicitHeight: 42
                    radius: Theme.radius
                    restColor: Theme.surfaceHigh
                    showBorder: Theme.borderWidth > 1
                    tactileShadow: Theme.hardShadow > 0
                    onClicked: root.cancel()

                    Txt { anchors.centerIn: parent; text: "Cancel"; font.weight: Font.Medium }
                }

                Clickable {
                    Layout.fillWidth: true
                    implicitHeight: 42
                    radius: Theme.radius
                    highlighted: true
                    tactileShadow: Theme.hardShadow > 0
                    enabled: root.answering
                    opacity: enabled || root.verifying ? 1 : 0.45
                    onClicked: root.submit()

                    BusyIcon {
                        anchors.centerIn: parent
                        visible: root.verifying
                        name: "progress_activity"
                        size: 20
                        busy: visible
                        color: Theme.accentText
                    }

                    Txt {
                        anchors.centerIn: parent
                        visible: !root.verifying
                        text: "Authenticate"
                        color: Theme.accentText
                        font.weight: Font.DemiBold
                    }
                }
            }
        }
    }
}
