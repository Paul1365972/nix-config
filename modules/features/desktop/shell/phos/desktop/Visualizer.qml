pragma ComponentBehavior: Bound

import QtQuick
import qs.theme
import qs.services

Item {
    id: root

    property bool animated: true
    readonly property bool active: visible && animated && (Media.player?.isPlaying ?? false) && !Shell.powerSaving

    readonly property real timeWrap: Math.PI * 16
    property bool spectrumHeld: false
    property real time: 0
    property real energy: 0
    property var levels: Array(Cava.barCount).fill(0)
    readonly property var contour: levels.map((level, index) => {
        const near = (levels[Math.max(0, index - 1)] + levels[Math.min(levels.length - 1, index + 1)]) * 2;
        const far = levels[Math.max(0, index - 2)] + levels[Math.min(levels.length - 1, index + 2)];
        return (level * 3 + near + far) / 9;
    })

    implicitWidth: parent?.width ?? 0
    implicitHeight: Math.round((parent?.height ?? 0) * 0.22)
    opacity: active ? 1 : 0

    Behavior on opacity { NumberAnimation { duration: 700; easing.type: Easing.InOutQuad } }

    function holdSpectrum(wanted: bool): void {
        if (wanted === spectrumHeld)
            return;
        spectrumHeld = wanted;
        if (wanted)
            Cava.acquire();
        else
            Cava.release();
    }

    onActiveChanged: holdSpectrum(active)
    Component.onCompleted: holdSpectrum(active)
    Component.onDestruction: holdSpectrum(false)

    FrameAnimation {
        running: root.opacity > 0
        onTriggered: {
            const follow = Math.min(1, frameTime * 16);
            root.time = (root.time + frameTime) % root.timeWrap;
            root.levels = root.levels.map((level, index) => level + ((Cava.bars[index] ?? 0) - level) * follow);
            const loudness = root.levels.reduce((sum, level) => sum + level, 0) / (root.levels.length * 100);
            root.energy += (Math.min(1, loudness * 2.4) - root.energy) * Math.min(1, frameTime * 6);
        }
    }

    Row {
        id: spectrumRow
        width: Cava.barCount
        height: 1

        Repeater {
            model: Cava.barCount

            Rectangle {
                required property int index
                readonly property real level: (root.contour[index] ?? 0) / 100

                width: 1
                height: 1
                color: Qt.rgba(level, level, level, 1)
            }
        }
    }

    ShaderEffectSource {
        id: spectrumSource
        sourceItem: spectrumRow
        textureSize: Qt.size(Cava.barCount, 1)
        hideSource: true
        smooth: true
    }

    ShaderEffect {
        anchors.fill: parent
        visible: root.opacity > 0

        property real time: root.time
        property real energy: root.energy
        property real viewWidth: width
        property real viewHeight: height
        property color primaryColor: Theme.accent
        property color secondaryColor: Theme.secondary
        property color tintColor: Theme.light ? Theme.bannerTint : Theme.textMuted
        property var spectrumTexture: spectrumSource

        fragmentShader: Qt.resolvedUrl("../shaders/ribbons.frag.qsb")
    }
}
