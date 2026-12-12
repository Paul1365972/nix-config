pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components
import ".."

BarModule {
    id: root

    property var faceIds: []
    property var spokenOrder: []

    readonly property int capacity: 3
    readonly property int portraitSize: 18
    readonly property int portraitStep: portraitSize + 4
    readonly property int extra: Voice.others.length - faceIds.length
    readonly property bool hiddenSpeaker: extra > 0 && Voice.others.some(person => person.speaking && !faceIds.includes(person.id))
    readonly property color ink: Theme.barText.hslLightness < 0.5 ? Theme.accentInk : Theme.accent

    idle: !Voice.inCall
    idleReason: "Appears during calls"
    acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
    implicitWidth: Math.min(220, row.implicitWidth + padding * 2)
    highlightColor: idle ? Theme.accent : Qt.tint(Theme.barSurface, Qt.alpha(ink, 0.14))

    Component.onCompleted: arrange()

    onClicked: mouse => {
        if (mouse.button === Qt.MiddleButton)
            Voice.toggleMute();
        else if (mouse.button === Qt.RightButton)
            Voice.toggleDeafen();
    }

    function arrange(): void {
        const present = Voice.others.map(person => person.id);
        const speaking = Voice.others.filter(person => person.speaking).map(person => person.id);
        spokenOrder = speaking.concat(spokenOrder.filter(id => present.includes(id) && !speaking.includes(id)));

        const ranked = spokenOrder.concat(present.filter(id => !spokenOrder.includes(id)));
        const seats = faceIds.map(id => present.includes(id) ? id : "");
        for (const id of ranked) {
            if (seats.includes(id))
                continue;
            const vacancy = seats.indexOf("");
            if (vacancy >= 0)
                seats[vacancy] = id;
            else if (seats.length < capacity)
                seats.push(id);
            else if (speaking.includes(id)) {
                const quiet = seats.filter(occupant => !speaking.includes(occupant));
                if (quiet.length > 0) {
                    const oldest = quiet.reduce((a, b) => ranked.indexOf(a) > ranked.indexOf(b) ? a : b);
                    seats[seats.indexOf(oldest)] = id;
                }
            }
        }
        faceIds = seats.filter(Boolean);
    }

    Connections {
        target: Voice
        function onOthersChanged(): void { root.arrange(); }
    }

    RowLayout {
        id: row
        anchors.centerIn: parent
        width: parent.width - 2 * root.padding
        spacing: 8

        Item {
            visible: root.faceIds.length > 0
            implicitWidth: Math.max(0, (root.faceIds.length - 1) * root.portraitStep + root.portraitSize)
            implicitHeight: 24

            Repeater {
                model: Voice.others.length

                Indicator {
                    id: portrait

                    required property int index
                    readonly property var person: Voice.others[index] ?? ({})
                    readonly property int seat: root.faceIds.indexOf(person.id)

                    visible: seat >= 0
                    x: seat * root.portraitStep
                    active: Boolean(person.speaking)

                    Avatar {
                        size: root.portraitSize
                        source: portrait.person.avatar ?? ""
                        fallbackText: portrait.person.name ?? ""
                    }
                }
            }
        }

        Indicator {
            visible: root.extra > 0
            Layout.leftMargin: -4
            active: root.hiddenSpeaker

            Txt {
                text: "+" + root.extra
                font.pixelSize: Theme.fontSmall
                font.weight: Font.DemiBold
                color: root.hiddenSpeaker ? root.ink : Theme.barMuted
            }
        }

        Txt {
            Layout.fillWidth: true
            Layout.maximumWidth: 105
            text: Voice.channel || "Voice"
            font.pixelSize: Theme.fontSmall + 1
            font.weight: Font.DemiBold
            color: Theme.barText
        }

        Indicator {
            active: Voice.selfEntry?.speaking ?? false

            Icon {
                name: Voice.deafened ? "headset_off" : Voice.muted ? "mic_off" : "mic"
                size: 16
                color: Voice.deafened || Voice.muted ? Theme.error : Theme.barText
            }
        }
    }

    component Indicator: Item {
        id: indicator

        required property bool active
        default property alias content: body.data

        implicitWidth: body.childrenRect.width
        implicitHeight: 24

        Item {
            id: body
            y: Math.round((parent.height - childrenRect.height) / 2) - 1
        }

        Rectangle {
            anchors { bottom: parent.bottom; bottomMargin: 1; horizontalCenter: parent.horizontalCenter }
            width: 11
            height: 2
            radius: 1
            color: root.ink
            opacity: indicator.active ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Theme.durationFast } }
        }
    }
}
