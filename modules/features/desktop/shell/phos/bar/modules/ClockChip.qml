import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.theme
import qs.services
import qs.components
import ".."

BarModule {
    id: root

    readonly property bool badge: face === "badge"
    readonly property bool dated: face === "full"
    readonly property bool comic: Theme.look.comicChips && !badge
    readonly property date now: options.seconds ? ticker.date : Shell.now
    readonly property string timeFormat: `${options.twelveHour ? "h" : "HH"}:mm${options.seconds ? ":ss" : ""}${options.twelveHour ? " AP" : ""}`
    readonly property color dateColor: highlighted ? Theme.accentText : (comic ? Theme.bannerInk : Theme.barMuted)
    readonly property color timeColor: {
        if (badge)
            return highlighted ? Theme.accent : Theme.accentText;
        return highlighted ? Theme.accentText : (comic ? Theme.bannerInk : Theme.barText);
    }

    chipFill: comic ? Theme.bannerSecondary : "transparent"
    chipBorder: comic
    implicitWidth: row.implicitWidth + (badge ? paddingTight : padding) * 2

    SystemClock {
        id: ticker
        enabled: root.options.seconds
        precision: SystemClock.Seconds
    }

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 6

        Readout {
            visible: root.dated
            text: root.now.toLocaleDateString(Qt.locale(), "ddd d. MMM")
            color: root.dateColor
            font.weight: Font.Normal
        }

        Rectangle {
            implicitWidth: time.implicitWidth + (root.badge ? 18 : 0)
            implicitHeight: root.badge ? 20 : time.implicitHeight
            radius: Theme.radiusFull
            color: root.badge ? (root.highlighted ? Theme.accentText : Theme.accent) : "transparent"
            border.width: root.badge && Theme.look.comicChips ? 1.5 : 0
            border.color: Theme.frame

            Readout {
                id: time
                anchors.centerIn: parent
                text: Qt.formatDateTime(root.now, root.timeFormat)
                color: root.timeColor
                font.pixelSize: Theme.fontBody
            }

            Rectangle {
                anchors { right: parent.right; top: parent.top; rightMargin: root.badge ? -2 : -5; topMargin: root.badge ? -3 : 0 }
                width: 8
                height: 8
                radius: 4
                color: Settings.doNotDisturb ? Theme.warning : root.highlighted ? Theme.accentText : root.badge ? Theme.barText : Theme.accent
                border.width: 1.5
                border.color: root.highlighted ? root.highlightColor : root.restColor.a > 0 ? root.restColor : Theme.barSurface
                scale: Notifications.count > 0 || Settings.doNotDisturb ? 1 : 0

                Behavior on scale { NumberAnimation { duration: Theme.duration; easing.type: Easing.OutBack } }
            }
        }
    }
}
