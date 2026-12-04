import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.theme
import qs.services
import qs.components

Clickable {
    id: root

    implicitWidth: row.implicitWidth + 24
    implicitHeight: 30
    highlightColor: Theme.surfaceHigh

    SystemClock {
        id: clock

        precision: SystemClock.Minutes
    }

    RowLayout {
        id: row

        anchors.centerIn: parent
        spacing: 8

        Icon {
            visible: Settings.doNotDisturb
            name: "notifications_off"
            size: 16
            color: Theme.textMuted
        }

        Txt {
            text: Qt.formatDateTime(clock.date, "ddd d MMM")
            color: Theme.textMuted
        }

        Txt {
            text: Qt.formatDateTime(clock.date, "HH:mm")
            font.weight: Font.DemiBold
        }

        Rectangle {
            visible: Notifications.count > 0 && !Settings.doNotDisturb
            Layout.preferredWidth: 7
            Layout.preferredHeight: 7
            radius: 3.5
            color: Theme.accent
        }
    }
}
