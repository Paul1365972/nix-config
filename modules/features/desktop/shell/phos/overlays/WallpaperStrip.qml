pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import Quickshell
import qs.theme
import qs.services
import qs.components
import "StripMath.js" as StripMath

Item {
    id: root

    property var entries: []
    property var thumbnails: ({})
    property string desktopPath
    property string lockPath
    property string selectedPath
    property real target: 0

    readonly property int count: entries.length
    readonly property int current: count > 0 ? StripMath.clamp(Math.round(target), 0, count - 1) : -1
    readonly property var currentEntry: entries[current] ?? null
    readonly property real shear: Math.tan((Theme.look.ribbonSkew || -12) * Math.PI / 180)
    readonly property real heroHeight: Math.round(Math.min(height, width * 0.46 * 9 / 16))
    readonly property real heroWidth: Math.round(heroHeight * 16 / 9)
    readonly property real sliceWidth: Math.round(heroHeight * 0.24)
    readonly property real sliceHeight: Math.round(heroHeight * 0.84)
    readonly property real gap: Math.max(10, Math.round(heroHeight * 0.03))
    readonly property real heroLeft: (width - heroWidth) / 2
    readonly property real decodeHeight: Math.round(heroHeight * (QsWindow.window?.devicePixelRatio ?? 1))
    readonly property int slots: StripMath.slotsFor(width, heroWidth, sliceWidth, gap, count)

    property real position: target
    property real hoverPoint: 0
    property real hoverStrength: 0
    property bool instant: true

    readonly property var frames: StripMath.frames({
        count: count,
        slots: slots,
        position: position,
        hoverPoint: hoverPoint,
        hoverStrength: hoverStrength,
        viewWidth: width,
        hero: heroWidth,
        slice: sliceWidth,
        heroHeight: heroHeight,
        sliceHeight: sliceHeight,
        gap: gap
    })

    signal activated(int index)

    function indexOf(path: string): int {
        return entries.findIndex(entry => entry.path === path);
    }

    function resolveSelection(): int {
        const index = indexOf(selectedPath);
        if (index >= 0)
            return index;
        selectedPath = entries[0]?.path ?? selectedPath;
        return 0;
    }

    function place(index: real): void {
        instant = true;
        target = index;
        instant = false;
    }

    function select(index: int): void {
        target = StripMath.clamp(index, 0, Math.max(0, entries.length - 1));
        selectedPath = entries[target]?.path ?? selectedPath;
    }

    function step(amount: int): void {
        select(current + amount);
    }

    function glideBy(amount: real): void {
        target = StripMath.clamp(target + amount, -0.35, Math.max(0, count - 1) + 0.35);
    }

    function snap(): void {
        select(Math.round(target));
    }

    function hover(index: int, inside: bool): void {
        if (inside) {
            hoverPoint = index;
            hoverStrength = 1;
        } else if (Math.round(hoverPoint) === index) {
            hoverStrength = 0;
        }
    }

    onEntriesChanged: place(resolveSelection())
    Component.onCompleted: {
        const landing = resolveSelection();
        place(landing - Math.min(2, landing));
        target = landing;
    }

    Behavior on position {
        enabled: !root.instant && Theme.animate
        SpringAnimation {
            spring: Theme.precise ? 6 : 3.6
            damping: Theme.spring ? 0.3 : Theme.precise ? 0.62 : 0.42
            epsilon: 0.0005
        }
    }

    Behavior on hoverPoint {
        enabled: Theme.animate
        SpringAnimation { spring: 7; damping: 0.55; epsilon: 0.001 }
    }

    Behavior on hoverStrength {
        NumberAnimation { duration: Theme.duration; easing.type: Easing.OutCubic }
    }

    Repeater {
        model: root.slots

        Item {
            id: slot

            required property int index

            readonly property var frame: root.frames[index] ?? null
            readonly property int entryIndex: frame?.index ?? -1
            readonly property var entry: root.entries[entryIndex] ?? null
            readonly property real near: frame?.near ?? 0
            readonly property real offset: frame?.offset ?? 99
            readonly property bool hero: entryIndex === root.current
            readonly property bool drawn: entry?.path === ""
            readonly property bool thumbnailed: !drawn && (root.thumbnails[entry?.name] ?? false)
            readonly property string image: {
                if (!entry || drawn)
                    return "";
                return thumbnailed ? `file://${Wallpapers.thumbnailOf(entry.path)}` : `file://${entry.path}`;
            }
            readonly property real lean: root.shear * height / 2
            readonly property real drift: StripMath.clamp(offset, -2, 2) * root.sliceWidth * 0.16
            readonly property real driftRoom: root.sliceWidth * 0.32

            visible: (frame?.visible ?? false) && entry !== null && opacity > 0
            x: frame?.left ?? 0
            y: (root.height - height) / 2
            width: frame?.width ?? 0
            height: frame?.height ?? 0
            z: hero ? 100 : 50 - Math.abs(offset)
            opacity: StripMath.edgeFade(x, width, root.width, root.sliceWidth * 1.4)
            transform: Matrix4x4 {
                matrix: Qt.matrix4x4(1, root.shear, 0, -slot.lean, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1)
            }

            RectangularShadow {
                visible: Theme.hardShadow === 0
                anchors.fill: parent
                offset: Qt.vector2d(0, 12 * slot.near + 4)
                blur: 18 + 22 * slot.near
                color: Qt.alpha("#000000", 0.22 + 0.3 * slot.near)
            }

            Rectangle {
                visible: Theme.hardShadow > 0
                x: Theme.shadowDx * (1 + slot.near)
                y: Theme.shadowDy * (1 + slot.near)
                width: parent.width
                height: parent.height
                color: Theme.shadowColor
                antialiasing: true
            }

            Item {
                anchors.fill: parent
                clip: true

                Rectangle {
                    anchors.fill: parent
                    color: Theme.surfaceHigh
                }

                Item {
                    x: -Math.abs(slot.lean) - slot.driftRoom / 2 - 1 - slot.drift
                    width: parent.width + 2 * Math.abs(slot.lean) + slot.driftRoom + 2
                    height: parent.height
                    transform: Matrix4x4 {
                        matrix: Qt.matrix4x4(1, -root.shear, 0, slot.lean, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1)
                    }

                    Icon {
                        anchors.centerIn: parent
                        visible: !slot.drawn && picture.status !== Image.Ready
                        name: picture.status === Image.Error ? "broken_image" : "image"
                        size: 30
                        color: Theme.textFaint
                    }

                    Image {
                        id: picture
                        anchors.fill: parent
                        source: slot.image
                        cache: false
                        sourceSize.height: root.decodeHeight
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        smooth: true
                        mipmap: true
                        opacity: status === Image.Ready ? 1 : 0

                        Behavior on opacity { NumberAnimation { duration: Theme.durationFast; easing.type: Easing.OutCubic } }
                    }

                    Loader {
                        anchors.fill: parent
                        active: slot.drawn
                        sourceComponent: Backdrop {}
                    }
                }

                Rectangle {
                    anchors.fill: parent
                    color: "#000000"
                    opacity: (1 - slot.near) * (0.42 - 0.3 * root.hoverStrength * StripMath.clamp(1 - Math.abs(slot.entryIndex - root.hoverPoint), 0, 1))
                }
            }

            Rectangle {
                anchors.fill: parent
                color: "transparent"
                antialiasing: true
                border.width: slot.hero ? Math.max(2, Theme.borderWidth + 1) : Math.max(1, Theme.borderWidth)
                border.color: slot.hero ? (Theme.hardShadow > 0 ? Theme.frame : Theme.text) : Qt.alpha(Theme.frame, 0.6)
            }

            Row {
                anchors { right: parent.right; top: parent.top; margins: 10 }
                spacing: 6
                transform: Matrix4x4 {
                    matrix: Qt.matrix4x4(1, -root.shear, 0, root.shear * 13, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1)
                }

                Repeater {
                    model: [
                        { icon: "check", shown: slot.entry !== null && slot.entry.path === root.desktopPath, fill: Theme.accent, ink: Theme.accentText },
                        { icon: "lock", shown: slot.entry !== null && slot.entry.path === (root.lockPath || root.desktopPath), fill: Theme.secondary, ink: Theme.accentText }
                    ]

                    Rectangle {
                        id: badge

                        required property var modelData

                        visible: modelData.shown
                        width: 26
                        height: 26
                        radius: Theme.radius > 0 ? 13 : 0
                        color: modelData.fill
                        border.width: Math.max(1, Theme.borderWidth)
                        border.color: Theme.frame
                        antialiasing: true

                        Icon {
                            anchors.centerIn: parent
                            name: badge.modelData.icon
                            size: 16
                            color: badge.modelData.ink
                        }
                    }
                }
            }

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onContainsMouseChanged: root.hover(slot.entryIndex, containsMouse && !slot.hero)
                onClicked: {
                    if (slot.hero)
                        root.activated(slot.entryIndex);
                    else
                        root.select(slot.entryIndex);
                }
            }
        }
    }
}
