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
    readonly property string dateStr: now.toLocaleDateString(Qt.locale(), "ddd d. MMM")
    readonly property string timeStr: Qt.formatDateTime(now, timeFormat)
    readonly property real fixedDateW: Math.ceil(dateMetrics.advanceWidth)
    readonly property real fixedTimeW: Math.ceil(timeMetrics.advanceWidth)
    readonly property color dateColor: highlighted ? Theme.accentText : (comic ? Theme.bannerInk : Theme.barMuted)
    readonly property color timeColor: {
        if (badge)
            return highlighted ? Theme.accent : Theme.accentText;
        return highlighted ? Theme.accentText : (comic ? Theme.bannerInk : Theme.barText);
    }

    chipFill: comic ? Theme.bannerSecondary : "transparent"
    chipBorder: comic
    implicitWidth: badge ? plate.width + (pillFrame ? 12 : 4) : fixedTimeW + (dated ? fixedDateW + 28 : 22)

    SystemClock {
        id: ticker
        enabled: root.options.seconds
        precision: SystemClock.Seconds
    }

    TextMetrics {
        id: dateMetrics
        text: root.dateStr
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSmall + 1
    }

    TextMetrics {
        id: timeMetrics
        text: root.timeStr.replace(/\d/g, "8")
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontBody
        font.weight: Font.Bold
    }

    Rectangle {
        id: plate
        anchors.centerIn: parent
        visible: root.badge
        width: root.fixedTimeW + 18
        height: 20
        radius: Theme.radiusFull
        color: root.highlighted ? Theme.accentText : Theme.accent
        border.width: Theme.look.comicChips ? 1.5 : 0
        border.color: Theme.frame
    }

    RowLayout {
        anchors.centerIn: parent
        spacing: 7

        Txt {
            visible: root.dated
            Layout.preferredWidth: root.fixedDateW
            horizontalAlignment: Text.AlignRight
            text: root.dateStr
            font.pixelSize: Theme.fontSmall + 1
            color: root.dateColor
        }

        Txt {
            Layout.preferredWidth: root.fixedTimeW
            horizontalAlignment: Text.AlignCenter
            text: root.timeStr
            font.pixelSize: Theme.fontBody
            font.weight: Font.Bold
            color: root.timeColor
        }
    }

    Rectangle {
        anchors { right: parent.right; top: parent.top; rightMargin: 5; topMargin: 4 }
        width: 6
        height: 6
        radius: 3
        color: Settings.doNotDisturb ? Theme.warning : Theme.accent
        opacity: (Notifications.count > 0 || Settings.doNotDisturb) ? 1 : 0
    }
}
