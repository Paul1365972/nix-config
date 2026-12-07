import QtQuick
import qs.theme
import qs.components

Item {
    id: root

    property WidgetHost host
    property real cardRadius: Math.max(Theme.radius, 12)
    default property alias body: surface.data

    readonly property string face: host?.face ?? ""
    readonly property var options: host?.options ?? ({})
    readonly property color bannerInk: Theme.bannerInk
    readonly property color pillFill: Theme.barSurface
    readonly property color pillInk: Theme.barText

    Rectangle {
        visible: Theme.hardShadow > 0
        x: Theme.look.key === "sekaipop" ? 0 : Theme.hardShadow
        y: Theme.hardShadow + 1
        width: parent.width
        height: parent.height
        radius: root.cardRadius
        color: Theme.shadowColor
    }

    Box {
        id: surface
        anchors.fill: parent
        radius: root.cardRadius
        color: Theme.look.panelOpacity < 1 ? Theme.panel : Theme.surface
        border.width: Theme.borderWidth
        border.color: Theme.frame
    }
}
