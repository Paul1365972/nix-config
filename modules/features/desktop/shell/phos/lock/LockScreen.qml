import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.UPower
import qs.theme
import qs.services
import qs.components

Item {
    id: root

    required property string password
    property bool busy: false
    property bool failed: false

    onBusyChanged: {
        if (!busy)
            passwordField.input.forceActiveFocus();
    }

    signal passwordEdited(string password)
    signal submitted

    readonly property bool isLightSurface: Theme.light && !Wallpapers.usingImage

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Rectangle {
        anchors.fill: parent
        color: Theme.background
    }

    Backdrop {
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
        brightness: Theme.light ? -0.06 : -0.14
    }

    Rectangle {
        anchors.fill: parent
        visible: Wallpapers.usingImage
        color: Qt.alpha("#000000", Theme.light ? 0.14 : 0.28)
    }

    Card {
        anchors.centerIn: parent
        width: 390
        height: contentColumn.implicitHeight + 52

        ColumnLayout {
            id: contentColumn
            anchors { fill: parent; margins: 26 }
            spacing: 16

            Rectangle {
                visible: Theme.rice.key === "sekaipop" || Theme.rice.key === "bruteon"
                Layout.alignment: Qt.AlignHCenter
                implicitWidth: badgeText.implicitWidth + 24
                implicitHeight: 28
                radius: Theme.radiusFull
                color: Theme.bannerTint
                border.width: Theme.borderWidth
                border.color: Theme.frame

                Txt {
                    id: badgeText
                    anchors.centerIn: parent
                    text: `${Theme.rice.name.toUpperCase()} · PHOS`
                    font.pixelSize: Theme.fontSmall
                    font.weight: Font.ExtraBold
                    color: Theme.text
                }
            }

            ColumnLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: 2

                Txt {
                    Layout.alignment: Qt.AlignHCenter
                    text: Qt.formatDateTime(clock.date, "HH:mm")
                    font.family: Theme.displayFamily
                    font.pixelSize: 74
                    font.weight: Theme.rice.displayWeight
                    color: Theme.text
                }

                Txt {
                    Layout.alignment: Qt.AlignHCenter
                    text: Theme.rice.key === "tsuki"
                        ? `[ PHOS · ${Qt.formatDateTime(clock.date, "yyyy.MM.dd")} ]`
                        : clock.date.toLocaleDateString(Qt.locale(), "dddd, d. MMMM")
                    font.pixelSize: Theme.fontBody + 1
                    color: Theme.textMuted
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Field {
                    id: passwordField
                    Layout.fillWidth: true
                    implicitHeight: 48
                    icon: "lock"
                    secret: true
                    enabled: !root.busy
                    placeholder: root.failed ? "Wrong password, try again" : root.busy ? "Checking…" : "Password"
                    border.width: root.failed || input.activeFocus ? 2 : Theme.borderWidth
                    border.color: root.failed ? Theme.error : input.activeFocus ? Theme.accent : Theme.outline
                    input.onTextEdited: root.passwordEdited(text)
                    onAccepted: root.submitted()
                    Component.onCompleted: input.forceActiveFocus()

                    Binding { target: passwordField; property: "text"; value: root.password }
                }

                IconButton {
                    implicitWidth: 48
                    implicitHeight: 48
                    icon: root.busy ? "hourglass_top" : "arrow_forward"
                    highlighted: root.password !== ""
                    restColor: Theme.surfaceHigh
                    tactileShadow: Theme.hardShadow > 0
                    enabled: !root.busy
                    onClicked: root.submitted()
                }
            }

            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: 16

                Txt {
                    visible: UPower.displayDevice?.isLaptopBattery ?? false
                    text: `${Math.round((UPower.displayDevice?.percentage ?? 0) * 100)}% battery`
                    font.pixelSize: Theme.fontSmall + 1
                    color: Theme.textMuted
                }

                Txt {
                    visible: Media.active
                    text: `♪  ${Media.player?.trackTitle ?? ""}`
                    font.pixelSize: Theme.fontSmall + 1
                    color: Theme.textMuted
                    Layout.maximumWidth: 220
                }
            }
        }
    }
}
