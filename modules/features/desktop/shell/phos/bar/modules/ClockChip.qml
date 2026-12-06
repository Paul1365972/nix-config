import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components
import ".."

BarModule {
    id: root

    panelName: "calendar"
    chipFill: Theme.rice.comicChips ? Theme.bannerSecondary : "transparent"
    chipBorder: Theme.rice.comicChips

    readonly property string dateStr: Shell.now.toLocaleDateString(Qt.locale(), "ddd d. MMM")
    readonly property string timeStr: Qt.formatDateTime(Shell.now, "HH:mm")
    readonly property real fixedDateW: Math.ceil(dateMetrics.advanceWidth)
    readonly property real fixedTimeW: Math.ceil(timeMetrics.advanceWidth)
    readonly property color dateColor: highlighted ? Theme.accentText : (Theme.rice.comicChips ? Theme.frame : Theme.barMuted)
    readonly property color timeColor: highlighted ? Theme.accentText : (Theme.rice.comicChips ? Theme.frame : Theme.barText)

    implicitWidth: fixedDateW + fixedTimeW + 28

    TextMetrics {
        id: dateMetrics
        text: root.dateStr
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSmall + 1
    }

    TextMetrics {
        id: timeMetrics
        text: "88:88"
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontBody
        font.weight: Font.Bold
    }

    RowLayout {
        anchors.centerIn: parent
        spacing: 7

        Txt {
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
