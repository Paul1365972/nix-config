pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components
import ".."

BarModule {
    id: root

    property var lineup: ({ faceIds: [], overflowCount: 0, hiddenSpeaking: false })
    property var spokenOrder: []

    readonly property int tokenLimit: 4
    readonly property var faceIds: lineup.faceIds
    readonly property color fgColor: highlighted ? Theme.accentText : Theme.barText
    readonly property color barAccent: Theme.barText.hslLightness < 0.5 ? Theme.accentInk : Theme.accent
    readonly property color ringColor: highlighted ? Theme.accentText : barAccent
    readonly property color stateTint: Voice.deafened ? Theme.error : Voice.muted ? Theme.warning : barAccent

    idle: !Voice.inCall
    idleReason: "Appears during calls"
    acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
    implicitWidth: Math.min(220, row.implicitWidth + padding * 2)

    Component.onCompleted: arrange()

    onClicked: mouse => {
        if (mouse.button === Qt.MiddleButton)
            Voice.toggleMute();
        else if (mouse.button === Qt.RightButton)
            Voice.toggleDeafen();
    }

    function arrange(): void {
        const everyone = Voice.participants;
        const present = everyone.map(entry => entry.id);
        const speaking = everyone.filter(entry => entry.speaking).map(entry => entry.id);
        const selfId = everyone.find(entry => entry.self)?.id ?? "";
        spokenOrder = speaking.concat(spokenOrder.filter(id => present.includes(id) && !speaking.includes(id)));

        const rank = id => (id === selfId ? 2 * present.length : 0)
            + (spokenOrder.includes(id) ? spokenOrder.indexOf(id) : present.length + present.indexOf(id));
        const weakest = ids => ids.reduce((weaker, id) => rank(id) > rank(weaker) ? id : weaker);
        const ranked = present.slice().sort((first, second) => rank(first) - rank(second));
        const capacity = present.length <= tokenLimit ? present.length : tokenLimit - 1;

        const seats = faceIds.map(id => present.includes(id) ? id : "");
        for (const id of ranked.filter(id => !seats.includes(id))) {
            if (seats.includes(""))
                seats[seats.indexOf("")] = id;
            else if (seats.length < capacity)
                seats.push(id);
        }
        const shown = seats.filter(id => id !== "");
        while (shown.length > capacity)
            shown.splice(shown.indexOf(weakest(shown)), 1);

        const contenders = ranked.filter(id => id !== selfId && speaking.includes(id) && !shown.includes(id));
        for (const id of contenders) {
            const quiet = shown.filter(occupant => !speaking.includes(occupant));
            if (quiet.length > 0)
                shown[shown.indexOf(weakest(quiet))] = id;
        }

        const next = {
            faceIds: shown,
            overflowCount: present.length - shown.length,
            hiddenSpeaking: contenders.some(id => !shown.includes(id))
        };
        if (JSON.stringify(next) !== JSON.stringify(lineup))
            lineup = next;
    }

    Connections {
        target: Voice

        function onParticipantsChanged(): void {
            root.arrange();
        }
    }

    Repeater {
        id: readyPictures
        model: Voice.count

        Avatar {
            required property int index

            visible: false
            source: Voice.participants[index]?.avatar ?? ""
        }
    }

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 6

        Item {
            id: faces

            readonly property int faceSize: 20
            readonly property int step: 13
            readonly property int ringGap: 1
            readonly property int ringWidth: 2
            readonly property int ringReach: ringGap + ringWidth
            readonly property int slotSize: faceSize + 2 * ringReach
            readonly property int tokenCount: root.faceIds.length + (root.lineup.overflowCount > 0 ? 1 : 0)

            visible: tokenCount > 0
            implicitWidth: tokenCount > 0 ? slotSize + (tokenCount - 1) * step : 0
            implicitHeight: slotSize

            Item {
                id: neighbourCutout
                width: faces.slotSize
                height: faces.slotSize
                visible: false
                layer.enabled: true

                Rectangle {
                    x: faces.step
                    width: faces.slotSize
                    height: width
                    radius: width / 2
                    antialiasing: true
                }
            }

            Repeater {
                model: root.faceIds.length

                Item {
                    id: slot

                    required property int index
                    readonly property string occupantId: root.faceIds[index] ?? ""
                    property string shownId
                    property var leavingEntry: ({})
                    readonly property var entry: Voice.participants.find(candidate => candidate.id === shownId) ?? ({})
                    readonly property var underlayEntry: arrival.running ? leavingEntry : entry

                    x: index * faces.step
                    width: faces.slotSize
                    height: faces.slotSize
                    layer.enabled: index < faces.tokenCount - 1
                    layer.effect: MultiEffect {
                        maskEnabled: true
                        maskInverted: true
                        maskSource: neighbourCutout
                        maskThresholdMin: 0.5
                        maskSpreadAtMin: 1
                    }

                    Component.onCompleted: shownId = occupantId
                    onOccupantIdChanged: {
                        if (shownId !== "" && occupantId !== shownId) {
                            leavingEntry = entry;
                            arrival.restart();
                        }
                        shownId = occupantId;
                    }

                    NumberAnimation {
                        id: arrival
                        target: face
                        property: "opacity"
                        from: 0
                        to: 1
                        duration: Theme.duration
                        easing.type: Easing.OutCubic
                    }

                    Avatar {
                        visible: arrival.running
                        x: faces.ringReach
                        y: faces.ringReach
                        size: faces.faceSize
                        source: slot.underlayEntry.avatar ?? ""
                        fallbackText: slot.underlayEntry.name ?? "?"
                    }

                    Avatar {
                        id: face
                        x: faces.ringReach
                        y: faces.ringReach
                        size: faces.faceSize
                        ringGap: faces.ringGap
                        ringWidth: faces.ringWidth
                        source: slot.entry.avatar ?? ""
                        fallbackText: slot.entry.name ?? "?"
                        speaking: Boolean(slot.entry.speaking)
                        ringColor: root.ringColor
                    }
                }
            }

            Avatar {
                visible: root.lineup.overflowCount > 0
                x: root.faceIds.length * faces.step + faces.ringReach
                y: faces.ringReach
                size: faces.faceSize
                ringGap: faces.ringGap
                ringWidth: faces.ringWidth
                label: `+${root.lineup.overflowCount}`
                speaking: root.lineup.hiddenSpeaking
                ringColor: root.ringColor
            }
        }

        Txt {
            Layout.maximumWidth: 105
            text: Voice.channel || "Voice"
            font.pixelSize: Theme.fontSmall + 1
            font.weight: Font.DemiBold
            color: root.fgColor
        }

        Icon {
            name: Voice.deafened ? "headset_off" : Voice.muted ? "mic_off" : "mic"
            size: 15
            color: root.highlighted ? Theme.accentText : root.stateTint
        }
    }
}
