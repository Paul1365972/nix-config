pragma ComponentBehavior: Bound

import QtQuick
import qs.theme
import qs.services
import qs.components
import "../services/Rhythm.js" as Rhythm

Item {
    id: root

    property string face: "auto"
    property bool animated: true
    property bool calm: false
    property bool sample: false
    property real sensitivity: 1
    property int barCount: 32
    property bool hanging: false

    readonly property var signatureFaces: ({ sekaipop: "highway", tsuki: "phosphor", higan: "ribbons", studio: "bars", bruteon: "bars" })
    readonly property var persistences: ({ highway: 0.8, phosphor: 0.9, ribbons: 0.82, wave: 0.86, ring: 0.85, bars: 0 })
    readonly property string shownFace: face === "auto" || face === "" ? signatureFaces[Theme.look.key] ?? "bars" : face
    readonly property bool running: visible && animated && width > 0 && height > 0
    readonly property bool listening: running && !sample
    readonly property bool resting: !sample && Cava.silent && presence < 0.01
    readonly property bool trailing: running && !calm && persistences[shownFace] > 0
    readonly property real shear: Math.tan((Theme.look.ribbonSkew || -12) * Math.PI / 180)
    readonly property real timeWrap: Math.PI * 64

    property var rhythm: Rhythm.create(Cava.bandCount)
    property int heardFrame: -1
    property real lastTick: 0
    property real time: 0
    property real travel: 0
    property real energy: 0
    property real pulse: 0
    property real presence: 0
    property real kickAge: 99
    property real kickStrength: 0
    property real lastKick: -10
    property bool registered: false
    property string stampWord: ""
    property int combo: 0
    property int telemetryCountdown: 0
    property real peakDecibels: -60
    property real meanDecibels: -60
    property real tempo: 0

    function decibels(level: real): real {
        return Math.max(-60, 20 * Math.log10(Math.max(level, 0.000001)));
    }

    function tick(): void {
        const now = Date.now();
        const delta = lastTick > 0 ? (now - lastTick) / 1000 : 1 / 60;
        lastTick = now;
        advance(delta);
    }

    function advance(delta: real): void {
        const fresh = sample || Cava.frame !== heardFrame;
        heardFrame = Cava.frame;
        const input = sample ? Rhythm.groove(time, Cava.bandCount) : Cava.levels;
        Rhythm.step(rhythm, sensitivity === 1 ? input : input.map(level => Math.min(1, level * sensitivity)), delta, fresh, sample || !Cava.silent);
        time = (time + delta) % timeWrap;
        travel = (travel + delta * (0.25 + 0.75 * rhythm.presence)) % 50;
        publish();
    }

    function prime(): void {
        rhythm = Rhythm.create(Cava.bandCount);
        for (let frame = 0; frame < 75; frame++)
            advance(1 / 60);
    }

    function publish(): void {
        const state = rhythm;
        const envelope = state.envelope;
        const caps = state.caps;
        effect.bandsA = Qt.matrix4x4(...envelope.slice(0, 16));
        effect.bandsB = Qt.matrix4x4(...envelope.slice(16, 32));
        effect.bandsC = Qt.matrix4x4(...envelope.slice(32, 48));
        effect.bandsD = Qt.matrix4x4(...envelope.slice(48, 64));
        effect.capsA = Qt.matrix4x4(...caps.slice(0, 16));
        effect.capsB = Qt.matrix4x4(...caps.slice(16, 32));
        effect.capsC = Qt.matrix4x4(...caps.slice(32, 48));
        effect.capsD = Qt.matrix4x4(...caps.slice(48, 64));
        effect.kickHits = Qt.matrix4x4(...Rhythm.laneHits(state, 0));
        effect.snareHits = Qt.matrix4x4(...Rhythm.laneHits(state, 1));
        effect.hatHits = Qt.matrix4x4(...Rhythm.laneHits(state, 2));
        effect.laneLevels = Qt.vector4d(Rhythm.laneLevel(state, 0), Rhythm.laneLevel(state, 1), Rhythm.laneLevel(state, 2), state.energy);

        const kick = state.lanes[0].hits[state.lanes[0].hits.length - 1];
        energy = state.energy;
        pulse = state.pulse;
        presence = state.presence;
        kickAge = kick ? state.clock - kick.time : 99;
        kickStrength = kick?.strength ?? 0;
        combo = state.combo;
        if (kick && kick.time !== lastKick) {
            lastKick = kick.time;
            stamp(kick.strength);
        }
        if (--telemetryCountdown <= 0) {
            telemetryCountdown = 7;
            const peak = envelope.reduce((highest, level) => Math.max(highest, level), 0);
            const square = envelope.reduce((sum, level) => sum + level * level, 0) / envelope.length;
            peakDecibels = decibels(peak);
            meanDecibels = decibels(Math.sqrt(square));
            tempo = state.tempo;
        }
    }

    function stamp(strength: real): void {
        if (shownFace !== "highway" || presence < 0.5 || strength < 0.5)
            return;
        const words = Theme.look.gaugeWords;
        stampWord = combo > 0 && combo % 50 === 0 ? words[0] : strength > 0.85 ? words[1] : strength > 0.65 ? words[2] : words[3];
        stampPop.restart();
    }

    function enlist(): void {
        if (listening === registered)
            return;
        Cava.readers += listening ? 1 : -1;
        registered = listening;
    }

    onListeningChanged: enlist()
    onRunningChanged: lastTick = 0
    onSampleChanged: if (sample) prime()
    Component.onCompleted: {
        enlist();
        if (sample)
            prime();
    }
    Component.onDestruction: if (registered) Cava.readers--

    FrameAnimation {
        running: root.running && !root.calm && !root.resting
        onTriggered: root.tick()
    }

    Timer {
        running: root.running && (root.calm || root.resting)
        interval: root.resting ? 50 : 33
        repeat: true
        onTriggered: root.tick()
    }

    Item {
        id: canvas

        anchors.fill: parent
        transform: Scale {
            origin.y: canvas.height / 2
            yScale: root.hanging ? -1 : 1
        }

        ShaderEffect {
            id: effect

            anchors.fill: parent

            property var history: trail
            property real time: root.time
            property real travel: root.travel
            property real energy: root.energy
            property real pulse: root.pulse
            property real presence: root.presence
            property real persistence: root.trailing ? root.persistences[root.shownFace] : 0
            property real kickAge: root.kickAge
            property real kickStrength: root.kickStrength
            property real shear: root.shear
            property real glow: Theme.light ? 0.45 : 1
            property real viewWidth: width
            property real viewHeight: height
            property real barCount: root.barCount
            property real cornerRadius: Theme.radiusFull
            property real outline: Theme.borderWidth > 1 ? 1.5 : 0
            property vector2d shadowOffset: Qt.vector2d(Theme.shadowDx, Theme.shadowDy)
            property vector4d laneLevels: Qt.vector4d(0, 0, 0, 0)
            property color primaryColor: Theme.accent
            property color secondaryColor: Theme.secondary
            property color tintColor: Theme.light ? Theme.bannerTint : Theme.textMuted
            property color shadeColor: Theme.bannerSecondary
            property color frameColor: Theme.frame
            property color floorColor: Theme.background
            property color shadowColor: Theme.shadowColor
            property color inkColor: Theme.light ? Theme.text : Qt.tint(Theme.accent, Qt.alpha("#ffffff", 0.7))
            property matrix4x4 bandsA
            property matrix4x4 bandsB
            property matrix4x4 bandsC
            property matrix4x4 bandsD
            property matrix4x4 capsA
            property matrix4x4 capsB
            property matrix4x4 capsC
            property matrix4x4 capsD
            property matrix4x4 kickHits
            property matrix4x4 snareHits
            property matrix4x4 hatHits

            fragmentShader: Qt.resolvedUrl(`../shaders/${root.shownFace}.frag.qsb`)
        }

        ShaderEffectSource {
            id: trail

            anchors.fill: parent
            sourceItem: effect
            recursive: true
            live: root.trailing
            hideSource: root.trailing
            visible: root.trailing
        }
    }

    Item {
        id: burst

        readonly property real lift: root.height * 0.5

        visible: root.shownFace === "highway" && opacity > 0
        x: root.width / 2 - width / 2 + root.shear * (lift - root.height * 0.8)
        y: root.hanging ? root.height - lift - height / 2 : lift - height / 2
        width: column.implicitWidth
        height: column.implicitHeight
        opacity: 0

        Column {
            id: column
            spacing: 2

            Stamp {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.stampWord
                angle: Math.atan(root.shear) * 180 / Math.PI * 0.5
            }

            Readout {
                anchors.horizontalCenter: parent.horizontalCenter
                visible: root.combo > 1
                text: `${root.combo}`
                color: Theme.light ? Theme.text : Theme.accent
                font.family: Theme.displayFamily
                font.pixelSize: Math.max(16, Math.min(30, root.height * 0.13))
                font.weight: Font.Black
            }
        }

        SequentialAnimation {
            id: stampPop

            ParallelAnimation {
                NumberAnimation { target: burst; property: "opacity"; to: 1; duration: 60 }
                NumberAnimation { target: burst; property: "scale"; from: 1.25; to: 1; duration: 260; easing.type: Easing.OutBack; easing.overshoot: 2 }
            }
            PauseAnimation { duration: 420 }
            NumberAnimation { target: burst; property: "opacity"; to: 0; duration: 380; easing.type: Easing.InCubic }
        }
    }

    Row {
        visible: root.shownFace === "phosphor" && root.height >= 72
        x: root.width - width - 22
        y: root.hanging ? root.height - height - 6 : 6
        spacing: 14
        opacity: 0.45 + 0.55 * root.presence

        Repeater {
            model: [
                { label: "PK", value: root.presence > 0.05 ? `${root.peakDecibels.toFixed(1).replace("-", "−")} dB` : "−∞ dB", template: "−00.0 dB" },
                { label: "RMS", value: root.presence > 0.05 ? `${root.meanDecibels.toFixed(1).replace("-", "−")} dB` : "−∞ dB", template: "−00.0 dB" },
                { label: "BPM", value: root.tempo > 0 ? `${Math.round(root.tempo)}` : "—", template: "000" }
            ]

            Row {
                id: reading

                required property var modelData

                spacing: 5

                Txt {
                    anchors.verticalCenter: parent.verticalCenter
                    text: reading.modelData.label
                    color: Theme.textFaint
                    font.family: Theme.monoFamily
                    font.pixelSize: 10
                }

                Readout {
                    anchors.verticalCenter: parent.verticalCenter
                    text: reading.modelData.value
                    template: reading.modelData.template
                    horizontalAlignment: Text.AlignLeft
                    color: Theme.light ? Theme.text : Theme.accent
                    font.family: Theme.monoFamily
                    font.pixelSize: 11
                }
            }
        }
    }
}
