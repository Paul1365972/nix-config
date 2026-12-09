import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components
import qs.panels
import ".."

BarModule {
    id: root

    readonly property string listName: "activity"
    readonly property var sample: ({ id: "sample", icon: "timer", label: "Timer", remaining: 754, duration: 1500 })
    readonly property var activity: Activity.top ?? (interactive ? null : sample)
    readonly property int others: Math.max(0, Activity.count - 1)
    readonly property string figures: Activity.readout(activity)
    readonly property string caption: figures === "" || options.label ? (activity?.label ?? "") : ""
    readonly property color ink: highlighted ? Theme.accentText : Theme.barText
    readonly property color tint: highlighted ? Theme.accentText : Activity.tint(activity, Theme.barText)

    shown: activity !== null
    highlighted: Shell.isOpen(listName, screen)
    chipBorder: Theme.look.comicChips
    implicitWidth: row.implicitWidth + padding * 2
    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton

    onClicked: mouse => {
        const action = mouse.button === Qt.RightButton ? "secondary" : "primary";
        if (mouse.button === Qt.MiddleButton || !Activity.run(activity.id, action))
            Shell.toggle(listName, screen);
    }

    Component.onCompleted: {
        Activity.readers++;
        if (slot.registers)
            Bars.setAnchor(listName, screen, slot);
    }
    Component.onDestruction: {
        Activity.readers--;
        Bars.clearAnchor(listName, screen, slot);
    }

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 6

        ActivityMark {
            activity: root.activity
            tint: root.tint
            size: 18
        }

        Txt {
            visible: root.caption !== ""
            Layout.maximumWidth: 110
            text: root.caption
            font.pixelSize: Theme.fontSmall + 1
            font.weight: Font.DemiBold
            color: root.ink
        }

        Readout {
            visible: root.figures !== ""
            text: root.figures
            color: root.ink
        }

        Clickable {
            visible: root.others > 0
            implicitWidth: count.implicitWidth + 10
            implicitHeight: 18
            restColor: Qt.alpha(root.ink, 0.16)
            onClicked: Shell.toggle(root.listName, root.screen)

            Txt {
                id: count
                anchors.centerIn: parent
                text: `+${root.others}`
                font.pixelSize: Theme.fontSmall - 1
                font.weight: Font.Bold
                color: root.ink
            }
        }
    }
}
