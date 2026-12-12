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

    readonly property bool pictured: Wallpapers.usingLockImage
    readonly property string userName: Quickshell.env("GREETER_USER") || Quickshell.env("USER") || "user"
    readonly property color footerInk: pictured ? Qt.alpha("#ffffff", 0.86) : Theme.textMuted

    signal passwordEdited(string password)
    signal submitted

    onBusyChanged: {
        if (!busy)
            passwordField.input.forceActiveFocus();
    }

    onFailedChanged: {
        if (failed)
            if (Theme.animate)
                shake.restart();
    }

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
        visible: !root.pictured
    }

    Image {
        id: picture
        anchors.fill: parent
        visible: false
        source: Wallpapers.lockSource
        sourceSize.width: root.width
        sourceSize.height: root.height
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
    }

    MultiEffect {
        anchors.fill: parent
        visible: root.pictured
        opacity: picture.status === Image.Ready ? 1 : 0
        source: picture
        blurEnabled: true
        blur: 1
        blurMax: 64
        brightness: Theme.light ? -0.06 : -0.14

        Behavior on opacity { NumberAnimation { duration: Theme.duration; easing.type: Easing.OutCubic } }
    }

    Rectangle {
        anchors.fill: parent
        visible: root.pictured
        color: Qt.alpha("#000000", Theme.light ? 0.14 : 0.28)
    }

    Column {
        anchors.centerIn: parent
        spacing: 30

        LockClock {
            anchors.horizontalCenter: parent.horizontalCenter
            now: clock.date
            overImage: root.pictured
        }

        Card {
            id: card

            property real shakeOffset: 0

            anchors.horizontalCenter: parent.horizontalCenter
            width: 400
            height: contentColumn.implicitHeight + 44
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
                id: contentColumn
                anchors { fill: parent; margins: 22 }
                spacing: 16

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 12

                    Avatar {
                        size: 46
                        fallbackText: root.userName
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 0

                        Txt {
                            Layout.fillWidth: true
                            text: root.userName
                            font.pixelSize: Theme.fontTitle
                            font.weight: Font.Bold
                        }

                        Txt {
                            Layout.fillWidth: true
                            text: root.failed ? "Wrong password, try again"
                                : root.busy ? "Checking…"
                                : Settings.isGreeter ? "Welcome back" : ""
                            color: root.failed ? Theme.error : Theme.textMuted
                            font.pixelSize: Theme.fontSmall + 1
                            font.weight: root.failed ? Font.Bold : Font.Normal
                        }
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
                        placeholder: "Password"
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
            }
        }

        Row {
            visible: batteryNote.visible || mediaNote.visible
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 18

            Txt {
                id: batteryNote
                visible: UPower.displayDevice?.isLaptopBattery ?? false
                text: `${Math.round((UPower.displayDevice?.percentage ?? 0) * 100)}% battery`
                color: root.footerInk
                font.pixelSize: Theme.fontSmall + 1
            }

            Txt {
                id: mediaNote
                visible: Media.active
                width: Math.min(implicitWidth, 260)
                text: `♪  ${Media.player?.trackTitle ?? ""}`
                color: root.footerInk
                font.pixelSize: Theme.fontSmall + 1
            }
        }

        Loader {
            anchors.horizontalCenter: parent.horizontalCenter
            active: !Settings.isGreeter && Voice.inCall
            visible: active
            sourceComponent: voicePill
        }
    }

    LockCurtain { anchors.fill: parent }

    Component {
        id: voicePill

        Rectangle {
            id: pill

            readonly property string status: Voice.deafened ? "deafened" : Voice.muted ? "muted" : ""

            implicitWidth: voiceRow.implicitWidth + 28
            implicitHeight: 32
            radius: Theme.radiusFull
            color: root.pictured ? Qt.alpha("#000000", 0.36) : Theme.surfaceHigh
            border.width: 1
            border.color: Qt.alpha(root.footerInk, 0.24)

            Row {
                id: voiceRow
                anchors.centerIn: parent
                spacing: 7

                Icon {
                    anchors.verticalCenter: parent.verticalCenter
                    name: Voice.deafened ? "headset_off" : Voice.muted ? "mic_off" : "graphic_eq"
                    size: 16
                    color: pill.status !== "" ? Theme.warning : root.footerInk
                }

                Txt {
                    anchors.verticalCenter: parent.verticalCenter
                    text: pill.status !== "" ? `In call · ${pill.status}` : "In call"
                    color: root.footerInk
                    font.pixelSize: Theme.fontSmall
                    font.weight: Font.DemiBold
                }
            }
        }
    }
}
