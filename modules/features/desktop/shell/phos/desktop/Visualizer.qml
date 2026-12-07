pragma ComponentBehavior: Bound

import QtQuick
import qs.theme
import qs.services

Item {
    id: root

    property string face: "ribbons"
    property bool animated: true
    property bool sample: false
    property real sensitivity: 1
    property int barCount: 32
    property bool hanging: false

    readonly property bool listening: visible && animated && !sample && (Media.player?.isPlaying ?? false) && !Shell.powerSaving
    readonly property bool lit: sample || (listening && !Cava.silent)
    readonly property bool smooth: face !== "bars"
    readonly property real timeWrap: Math.PI * 16
    readonly property var sampleLevels: Array.from({ length: Cava.bandCount }, (unused, index) => {
        const position = index / Cava.bandCount;
        return (0.2 + 0.62 * Math.pow(Math.sin(position * 7.3 + 0.6), 2) + 0.14 * Math.sin(position * 31)) * (1 - 0.72 * position);
    })

    property real time: 0
    property real loudness: 0
    readonly property real energy: sample ? 0.6 : loudness
    property var levels: Array(Cava.bandCount).fill(0)
    readonly property var shaped: (sample ? sampleLevels : levels).map((level, index, all) => {
        if (!smooth)
            return Math.min(1, level * sensitivity);
        const near = (all[Math.max(0, index - 1)] + all[Math.min(all.length - 1, index + 1)]) * 3;
        const mid = (all[Math.max(0, index - 2)] + all[Math.min(all.length - 1, index + 2)]) * 2;
        const far = all[Math.max(0, index - 3)] + all[Math.min(all.length - 1, index + 3)];
        return Math.min(1, (level * 4 + near + mid + far) / 16 * sensitivity);
    })

    opacity: lit ? 1 : 0

    Behavior on opacity { NumberAnimation { duration: 700; easing.type: Easing.InOutQuad } }

    onListeningChanged: Cava.readers += listening ? 1 : -1
    Component.onDestruction: Cava.readers -= listening ? 1 : 0

    FrameAnimation {
        running: root.opacity > 0 && !root.sample
        onTriggered: {
            const follow = Math.min(1, frameTime * 18);
            root.time = (root.time + frameTime) % root.timeWrap;
            root.levels = root.levels.map((level, index) => level + ((Cava.levels[index] ?? 0) - level) * follow);
            const mean = root.levels.reduce((sum, level) => sum + level, 0) / root.levels.length;
            root.loudness += (Math.min(1, mean * 2.4) - root.loudness) * Math.min(1, frameTime * 6);
        }
    }

    ShaderEffect {
        anchors.fill: parent
        visible: root.opacity > 0
        transform: Scale {
            origin.y: root.height / 2
            yScale: root.hanging ? -1 : 1
        }

        property real time: root.time
        property real energy: root.energy
        property real viewWidth: width
        property real viewHeight: height
        property real barCount: root.barCount
        property real cornerRadius: Theme.radiusFull
        property real outline: Theme.borderWidth > 1 ? 1.5 : 0
        property color primaryColor: Theme.accent
        property color secondaryColor: Theme.secondary
        property color tintColor: Theme.light ? Theme.bannerTint : Theme.textMuted
        property color shadeColor: Theme.bannerSecondary
        property color frameColor: Theme.frame
        property matrix4x4 bandsA: Qt.matrix4x4(...root.shaped.slice(0, 16))
        property matrix4x4 bandsB: Qt.matrix4x4(...root.shaped.slice(16, 32))
        property matrix4x4 bandsC: Qt.matrix4x4(...root.shaped.slice(32, 48))
        property matrix4x4 bandsD: Qt.matrix4x4(...root.shaped.slice(48, 64))

        fragmentShader: Qt.resolvedUrl(`../shaders/${root.face}.frag.qsb`)
    }
}
