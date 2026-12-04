import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.UPower
import Quickshell.Wayland
import qs.theme
import qs.services
import qs.components

WlSessionLockSurface {
    id: root

    property string password
    property bool failed
    property bool busy

    signal passwordEdited(string text)
    signal submitted

    color: Theme.background

    GlowWallpaper {
        id: glow

        anchors.fill: parent
        visible: !Wallpapers.usingImage
    }

    Image {
        id: picture

        anchors.fill: parent
        visible: false
        source: Wallpapers.source
        sourceSize.width: root.width
        sourceSize.height: root.height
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

    SystemClock {
        id: clock

        precision: SystemClock.Minutes
    }

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height * 0.22
        spacing: 0

        Txt {
            Layout.alignment: Qt.AlignHCenter
            text: Qt.formatDateTime(clock.date, "HH:mm")
            font.pixelSize: 132
            font.weight: Font.Light
            color: "#ffffff"
        }

        Txt {
            Layout.alignment: Qt.AlignHCenter
            text: Qt.formatDateTime(clock.date, "dddd, d MMMM")
            font.pixelSize: Theme.fontTitle + 6
            color: Qt.alpha("#ffffff", 0.9)
        }
    }

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: parent.height * 0.18
        spacing: 14

        Box {
            id: field

            Layout.alignment: Qt.AlignHCenter
            implicitWidth: 340
            implicitHeight: 54
            radius: height / 2
            color: Theme.panel
            border.width: 2
            border.color: root.failed ? Theme.error : input.activeFocus ? Theme.accent : "transparent"
            transform: Translate {
                id: shift
            }

            SequentialAnimation {
                id: shake

                loops: 1
                NumberAnimation {
                    target: shift
                    property: "x"
                    to: 14
                    duration: 50
                }
                NumberAnimation {
                    target: shift
                    property: "x"
                    to: -12
                    duration: 70
                }
                NumberAnimation {
                    target: shift
                    property: "x"
                    to: 6
                    duration: 60
                }
                NumberAnimation {
                    target: shift
                    property: "x"
                    to: 0
                    duration: 60
                }
            }

            Connections {
                target: root

                function onFailedChanged(): void {
                    if (root.failed)
                        shake.start();
                }
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 20
                anchors.rightMargin: 8
                spacing: 10

                Icon {
                    name: "lock"
                    size: 20
                    color: Theme.textMuted
                }

                TextInput {
                    id: input

                    Layout.fillWidth: true
                    text: root.password
                    color: Theme.text
                    font.family: Theme.fontFamily
                    font.pixelSize: 18
                    font.letterSpacing: 3
                    echoMode: TextInput.Password
                    passwordCharacter: "●"
                    focus: true
                    enabled: !root.busy
                    onTextEdited: root.passwordEdited(text)
                    onAccepted: root.submitted()
                    Component.onCompleted: forceActiveFocus()

                    Txt {
                        anchors.fill: parent
                        visible: input.text === ""
                        text: root.failed ? "Wrong password, try again" : root.busy ? "Checking…" : "Password"
                        color: root.failed ? Theme.error : Theme.textFaint
                        font.letterSpacing: 0
                    }
                }

                IconButton {
                    icon: root.busy ? "hourglass_top" : "arrow_forward"
                    highlighted: root.password !== ""
                    onClicked: root.submitted()
                }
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
