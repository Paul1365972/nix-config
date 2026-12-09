pragma ComponentBehavior: Bound

import QtQuick
import qs.theme
import qs.services
import qs.components
import qs.desktop
import "../desktop/SnapMath.js" as SnapMath

Item {
    id: root

    property real sceneScale: 1
    property DesktopScene scene

    readonly property real unit: 1 / Math.max(0.1, sceneScale)
    readonly property real thickness: Math.max(1, Math.round(2 * unit))
    readonly property WidgetHost pinnedHost: scene?.hostFor(Edit.selectedWidget) ?? null
    readonly property var body: pinnedHost?.visible ? Qt.rect(pinnedHost.x, pinnedHost.y, pinnedHost.width, pinnedHost.height) : null
    readonly property var pin: body === null ? null
        : pinnedHost.dragging ? SnapMath.anchored(body, scene.desk)
        : SnapMath.pinned(body, scene.desk, pinnedHost.placement.anchor)
    readonly property var corner: pin === null ? ({ x: 0, y: 0 }) : SnapMath.corner(body, pin.anchor)

    function tintFor(label: string): color {
        if (label.startsWith("="))
            return Theme.warning;
        if (label === "FLUSH")
            return Theme.secondary;
        return Theme.accent;
    }

    function inkOn(tint: color): color {
        return tint.r * 0.299 + tint.g * 0.587 + tint.b * 0.114 > 0.55 ? "#161616" : "#ffffff";
    }

    Repeater {
        model: Edit.guides

        Guide {
            tint: root.tintFor(label)
        }
    }

    Repeater {
        model: root.pin === null ? [] : SnapMath.gaps(root.body, root.scene.desk, root.pin)

        Guide {}
    }

    Bracket {
        visible: root.pin !== null
    }

    Tag {
        id: readout

        readonly property real inset: Math.round(10 * root.unit)
        readonly property real shownWidth: width * root.unit
        readonly property real shownHeight: height * root.unit
        readonly property var anchor: root.pin?.anchor ?? ({ x: "start", y: "start" })

        visible: root.pin !== null
        transformOrigin: Item.TopLeft
        x: anchor.x === "end" ? root.corner.x - inset - shownWidth : anchor.x === "start" ? root.corner.x + inset : root.corner.x - shownWidth / 2
        y: anchor.y === "end" ? root.corner.y - inset - shownHeight : root.corner.y + inset
        label: root.pin === null ? "" : SnapMath.readout(root.pin)
    }

    component Tag: Rectangle {
        id: tag

        property string label
        property color tint: Theme.accent
        readonly property color ink: root.inkOn(tint)

        width: tagLabel.implicitWidth + 16
        height: 20
        scale: root.unit
        radius: Theme.look.pills ? height / 2 : Theme.radiusSmall
        color: tint
        border.width: Theme.borderWidth > 1 ? 1.5 : 0
        border.color: ink

        Readout {
            id: tagLabel
            anchors.centerIn: parent
            text: tag.label
            color: tag.ink
            font.pixelSize: 10
            font.weight: Font.ExtraBold
            font.letterSpacing: 0.9
        }
    }

    component Guide: Item {
        id: guide

        required property var modelData
        property color tint: Theme.accent
        readonly property bool vertical: modelData.orientation === "v"
        readonly property string label: modelData.label ?? ""
        readonly property real span: Math.max(0, modelData.end - modelData.start)

        x: vertical ? Math.round(modelData.pos - root.thickness / 2) : modelData.start
        y: vertical ? modelData.start : Math.round(modelData.pos - root.thickness / 2)
        width: vertical ? root.thickness : span
        height: vertical ? span : root.thickness

        Rectangle {
            anchors.fill: parent
            color: guide.tint
        }

        Repeater {
            model: 2

            Rectangle {
                required property int index
                readonly property real reach: Math.round(9 * root.unit)

                x: guide.vertical ? (guide.width - reach) / 2 : (index === 0 ? 0 : guide.width - root.thickness)
                y: guide.vertical ? (index === 0 ? 0 : guide.height - root.thickness) : (guide.height - reach) / 2
                width: guide.vertical ? reach : root.thickness
                height: guide.vertical ? root.thickness : reach
                color: guide.tint
            }
        }

        Tag {
            readonly property real reachX: width * root.unit / 2 + 6
            readonly property real reachY: height * root.unit / 2 + 6
            readonly property real centerX: guide.vertical ? guide.x + guide.width / 2 : guide.x + guide.span * 0.62
            readonly property real centerY: guide.vertical ? guide.y + guide.span * 0.38 : guide.y + guide.height / 2

            visible: guide.label !== ""
            x: Math.max(reachX, Math.min(root.width - reachX, centerX)) - guide.x - width / 2
            y: Math.max(reachY, Math.min(root.height - reachY, centerY)) - guide.y - height / 2
            label: guide.label
            tint: guide.tint
        }
    }

    component Bracket: Item {
        id: bracket

        readonly property var anchor: root.pin?.anchor ?? ({ x: "start", y: "start" })
        readonly property real weight: Math.max(2, Math.round(3 * root.unit))
        readonly property real reach: Math.round(18 * root.unit)

        function low(side: string, at: real): real {
            return side === "start" ? at - weight / 2 : at - reach;
        }

        function high(side: string, at: real): real {
            return side === "end" ? at + weight / 2 : at + reach;
        }

        Rectangle {
            x: bracket.low(bracket.anchor.x, root.corner.x)
            y: root.corner.y - bracket.weight / 2
            width: bracket.high(bracket.anchor.x, root.corner.x) - x
            height: bracket.weight
            color: Theme.accent
        }

        Rectangle {
            x: root.corner.x - bracket.weight / 2
            y: bracket.low(bracket.anchor.y, root.corner.y)
            width: bracket.weight
            height: bracket.high(bracket.anchor.y, root.corner.y) - y
            color: Theme.accent
        }
    }
}
