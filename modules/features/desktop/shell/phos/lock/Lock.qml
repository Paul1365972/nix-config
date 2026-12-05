pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pam
import Quickshell.Services.UPower
import Quickshell.Wayland
import qs.theme
import qs.services
import qs.components

Scope {
    id: root

    property string password: ""
    property bool failed: false

    function engage(): void {
        state.locked = true;
        marker.setText("locked\n");
    }

    function release(): void {
        state.locked = false;
        Quickshell.execDetached(["rm", "-f", marker.path]);
    }

    function unlock(): void {
        if (pam.active)
            return;
        failed = false;
        pam.start();
    }

    PersistentProperties {
        id: state
        reloadableId: "lock"
        property bool locked: false
    }

    // A marker on disk re-engages the lock when the shell process restarts while locked.
    FileView {
        id: marker
        path: `${Quickshell.env("HOME")}/.local/state/phos/locked`
        printErrors: false
        onLoaded: state.locked = true
    }

    WlSessionLock {
        locked: state.locked
        onLockedChanged: {
            if (!locked)
                return;
            Shell.active = "";
            root.password = "";
            root.failed = false;
        }

        WlSessionLockSurface {
            id: surface

            color: Theme.background

            GlowWallpaper {
                anchors.fill: parent
                visible: !Wallpapers.usingImage
            }

            Image {
                id: picture
                anchors.fill: parent
                visible: false
                source: Wallpapers.source
                sourceSize.width: surface.width
                sourceSize.height: surface.height
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
            }

            MultiEffect {
                anchors.fill: parent
                visible: Wallpapers.usingImage
                source: picture
                blurEnabled: true
                blur: 1
                blurMax: 64
                brightness: -0.12
            }

            Rectangle {
                anchors.fill: parent
                color: Qt.alpha("#000000", 0.25)
            }

            ColumnLayout {
                anchors.horizontalCenter: parent.horizontalCenter
                y: parent.height * 0.22
                spacing: 0

                Txt {
                    Layout.alignment: Qt.AlignHCenter
                    text: Qt.formatDateTime(Shell.now, "HH:mm")
                    font.pixelSize: 132
                    font.weight: Font.Light
                    color: "#ffffff"
                }

                Txt {
                    Layout.alignment: Qt.AlignHCenter
                    text: Qt.formatDateTime(Shell.now, "dddd, d MMMM")
                    font.pixelSize: Theme.fontTitle + 6
                    color: Qt.alpha("#ffffff", 0.9)
                }
            }

            ColumnLayout {
                anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: parent.height * 0.18 }
                spacing: 14

                RowLayout {
                    Layout.alignment: Qt.AlignHCenter
                    spacing: 8

                    Field {
                        id: passwordField
                        Layout.preferredWidth: 300
                        implicitHeight: 54
                        icon: "lock"
                        secret: true
                        enabled: !pam.active
                        placeholder: root.failed ? "Wrong password, try again" : pam.active ? "Checking…" : "Password"
                        border.color: root.failed ? Theme.error : Theme.accent
                        input.onTextEdited: root.password = text
                        onAccepted: root.unlock()
                        Component.onCompleted: input.forceActiveFocus()

                        Binding { target: passwordField; property: "text"; value: root.password }
                    }

                    IconButton {
                        icon: pam.active ? "hourglass_top" : "arrow_forward"
                        highlighted: root.password !== ""
                        enabled: !pam.active
                        onClicked: root.unlock()
                    }
                }

                RowLayout {
                    Layout.alignment: Qt.AlignHCenter
                    spacing: 18

                    Txt {
                        visible: UPower.displayDevice?.isLaptopBattery ?? false
                        text: `${Math.round((UPower.displayDevice?.percentage ?? 0) * 100)}% battery`
                        color: Qt.alpha("#ffffff", 0.8)
                    }

                    Txt {
                        visible: Media.active
                        text: `♪  ${Media.player?.trackTitle ?? ""}`
                        color: Qt.alpha("#ffffff", 0.8)
                        Layout.maximumWidth: 320
                    }
                }
            }
        }
    }

    PamContext {
        id: pam
        config: "quickshell"
        onResponseRequiredChanged: {
            if (responseRequired)
                respond(root.password);
        }
        onCompleted: result => {
            root.password = "";
            if (result === PamResult.Success)
                root.release();
            else
                root.failed = true;
        }
    }

    IpcHandler {
        target: "lock"
        function lock(): void { root.engage(); }
    }
}
