import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.theme
import qs.services
import qs.components
import ".."

WidgetCard {
    id: root

    readonly property string hostName: hostFile.text().trim() || Quickshell.env("HOSTNAME") || ""
    readonly property int dayPercent: Math.round(((Shell.now.getHours() * 60 + Shell.now.getMinutes()) / 1440) * 100)
    readonly property string greeting: {
        const hour = Shell.now.getHours();
        return hour < 12 ? "GOOD MORNING" : hour < 18 ? "GOOD AFTERNOON" : "GOOD EVENING";
    }

    implicitWidth: 320
    implicitHeight: column.implicitHeight + 24

    Component.onCompleted: SystemMetrics.readers++
    Component.onDestruction: SystemMetrics.readers--

    ColumnLayout {
        id: column
        anchors { fill: parent; margins: 12 }
        spacing: 10

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 54
            radius: 14
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0; color: Theme.bannerTint }
                GradientStop { position: 1; color: Theme.bannerSecondary }
            }
            border.width: Theme.borderWidth
            border.color: Theme.frame

            RowLayout {
                anchors { fill: parent; leftMargin: 10; rightMargin: 10 }
                spacing: 10

                Rectangle {
                    implicitWidth: 36
                    implicitHeight: 36
                    radius: 12
                    color: root.pillFill

                    Icon { anchors.centerIn: parent; name: "auto_awesome"; size: 20; color: Theme.accent }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: -1

                    Txt {
                        Layout.fillWidth: true
                        text: Quickshell.env("USER")
                        font.pixelSize: 15
                        font.weight: Font.ExtraBold
                        color: root.bannerInk
                    }

                    Txt {
                        Layout.fillWidth: true
                        visible: root.hostName !== ""
                        text: `@${root.hostName}`
                        font.pixelSize: 10
                        font.weight: Font.Bold
                        color: Qt.alpha(root.bannerInk, 0.72)
                    }
                }

                Rectangle {
                    implicitWidth: greetTxt.implicitWidth + 14
                    implicitHeight: 22
                    radius: 999
                    color: root.pillFill

                    Txt {
                        id: greetTxt
                        anchors.centerIn: parent
                        text: root.greeting
                        font.pixelSize: 9
                        font.weight: Font.ExtraBold
                        color: root.pillInk
                    }
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 6

            BadgeTile { label: "UPTIME"; value: SystemMetrics.uptimeLabel; fill: root.pillFill; ink: root.pillInk }
            BadgeTile { label: "CPU"; value: `${SystemMetrics.cpuPercent}%`; fill: Theme.bannerTint; ink: root.bannerInk }
            BadgeTile { label: "RAM"; value: `${SystemMetrics.memoryPercent}%`; fill: Theme.bannerSecondary; ink: root.bannerInk }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Txt { text: "TODAY"; font.pixelSize: 9; font.weight: Font.ExtraBold; color: Theme.textMuted }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 10
                radius: 5
                color: Theme.surfaceHigh
                border.width: 1.5
                border.color: Theme.frame

                Rectangle {
                    width: Math.max(height, parent.width * root.dayPercent / 100)
                    height: parent.height
                    radius: 5
                    color: Theme.accent
                    border.width: 1.5
                    border.color: Theme.frame
                }
            }

            Rectangle {
                implicitWidth: 38
                implicitHeight: 20
                radius: 999
                color: root.pillFill

                Readout {
                    anchors.centerIn: parent
                    text: `${root.dayPercent}%`
                    font.pixelSize: 9
                    font.weight: Font.ExtraBold
                    color: root.pillInk
                }
            }
        }
    }

    FileView {
        id: hostFile
        path: "/etc/hostname"
        blockLoading: true
        printErrors: false
    }

    component BadgeTile: Rectangle {
        id: badge
        property string label
        property string value
        property color fill
        property color ink

        Layout.fillWidth: true
        implicitHeight: 42
        radius: 11
        color: fill
        border.width: Theme.borderWidth
        border.color: Theme.frame

        ColumnLayout {
            anchors.centerIn: parent
            spacing: -1

            Txt {
                Layout.alignment: Qt.AlignHCenter
                text: badge.label
                font.pixelSize: 8
                font.weight: Font.ExtraBold
                color: Qt.alpha(badge.ink, 0.78)
            }
            Readout {
                Layout.alignment: Qt.AlignHCenter
                text: badge.value
                font.pixelSize: 13
                font.weight: Font.ExtraBold
                color: badge.ink
            }
        }
    }
}
