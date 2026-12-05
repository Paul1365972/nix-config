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

    signal passwordEdited(string password)
    signal submitted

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
            text: Qt.formatDateTime(clock.date, "HH:mm")
            font.family: Theme.displayFamily
            font.pixelSize: Theme.fontDisplay * 1.3
            font.weight: Theme.rice.displayWeight
            color: "#ffffff"
        }

        Txt {
            Layout.alignment: Qt.AlignHCenter
            text: clock.date.toLocaleDateString(Qt.locale(), "dddd, d. MMMM")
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
                enabled: !root.busy
                placeholder: root.failed ? "Wrong password, try again" : root.busy ? "Checking…" : "Password"
                border.color: root.failed ? Theme.error : Theme.accent
                input.onTextEdited: root.passwordEdited(text)
                onAccepted: root.submitted()
                Component.onCompleted: input.forceActiveFocus()

                Binding { target: passwordField; property: "text"; value: root.password }
            }

            IconButton {
                icon: root.busy ? "hourglass_top" : "arrow_forward"
                highlighted: root.password !== ""
                enabled: !root.busy
                onClicked: root.submitted()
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
