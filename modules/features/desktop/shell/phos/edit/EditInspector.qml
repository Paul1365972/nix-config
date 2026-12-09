pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.components

RowLayout {
    id: root

    required property var entry
    required property var settings
    property string placeholder: ""
    property string note: ""

    signal faceChosen(string key)
    signal optionChosen(string key, var value)
    signal dismissed

    readonly property var faces: entry?.faces ?? []
    readonly property string effectiveFace: settings.face === "auto" && entry?.id === "visualizer"
        ? ({ sekaipop: "highway", tsuki: "phosphor", higan: "ribbons", studio: "bars", bruteon: "bars" }[Theme.look.key] ?? "bars")
        : settings.face
    readonly property var options: (entry?.options ?? []).filter(option => option.faces === undefined || option.faces.includes(effectiveFace))
    readonly property bool configurable: faces.length > 1 || options.length > 0
    readonly property var controls: ({ bool: toggle, number: stepper, choice: choice })

    spacing: 10

    Txt {
        visible: root.entry === null
        Layout.fillWidth: true
        text: root.placeholder
        color: Theme.textFaint
        font.pixelSize: Theme.fontSmall
    }

    Rectangle {
        visible: root.entry !== null
        implicitWidth: nameRow.implicitWidth + 22
        implicitHeight: 32
        radius: Theme.radiusFull
        color: "transparent"
        border.width: 2
        border.color: Theme.accentInk

        Row {
            id: nameRow
            anchors.centerIn: parent
            spacing: 6

            Icon {
                anchors.verticalCenter: parent.verticalCenter
                name: root.entry?.icon ?? ""
                size: 16
                filled: true
                color: Theme.accentInk
            }

            Txt {
                anchors.verticalCenter: parent.verticalCenter
                text: root.entry?.label ?? ""
                font.pixelSize: Theme.fontSmall + 1
                font.weight: Font.Bold
            }
        }
    }

    RowLayout {
        visible: root.entry !== null && root.note !== ""
        spacing: 5

        Icon {
            name: "visibility_off"
            size: 15
            color: Theme.textMuted
        }

        Txt {
            text: root.note
            color: Theme.textMuted
            font.pixelSize: Theme.fontSmall
            font.weight: Font.DemiBold
        }
    }

    Flickable {
        id: scroller
        visible: root.entry !== null
        Layout.fillWidth: true
        Layout.preferredHeight: 32
        contentWidth: row.implicitWidth
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        WheelHandler {
            onWheel: event => {
                const delta = event.angleDelta.y !== 0 ? event.angleDelta.y : event.angleDelta.x;
                scroller.contentX = Math.max(0, Math.min(Math.max(0, scroller.contentWidth - scroller.width), scroller.contentX - delta));
            }
        }

        Row {
            id: row
            height: parent.height
            spacing: 14

            Txt {
                visible: !root.configurable
                anchors.verticalCenter: parent.verticalCenter
                text: "Nothing to set here"
                color: Theme.textFaint
                font.pixelSize: Theme.fontSmall
            }

            Labelled {
                visible: root.faces.length > 1
                label: "Face"

                Segmented {
                    height: 32
                    width: implicitWidth
                    options: root.faces
                    currentKey: root.settings.face
                    onSelected: key => root.faceChosen(key)
                }
            }

            Repeater {
                model: root.options

                Loader {
                    id: control

                    required property var modelData
                    readonly property var value: root.settings.options[modelData.key] ?? modelData.default

                    anchors.verticalCenter: parent.verticalCenter
                    sourceComponent: root.controls[modelData.type]
                }
            }
        }
    }

    IconButton {
        visible: root.entry !== null
        implicitWidth: 32
        implicitHeight: 32
        icon: "close"
        iconSize: 17
        iconColor: Theme.textMuted
        onClicked: root.dismissed()
    }

    Component {
        id: toggle

        Chip {
            readonly property var option: parent.modelData

            implicitHeight: 32
            icon: highlighted ? "check" : "close"
            label: option.label
            highlighted: parent.value === true
            onClicked: root.optionChosen(option.key, !highlighted)
        }
    }

    Component {
        id: stepper

        Labelled {
            id: field

            readonly property var option: parent.modelData
            readonly property int value: parent.value

            label: option.label

            Box {
                width: 92
                height: 32
                radius: Theme.radiusFull
                color: Theme.surfaceHigh
                border.width: Theme.borderWidth > 1 ? Theme.borderWidth : 0
                border.color: Theme.frame

                StepButton {
                    anchors.left: parent.left
                    icon: "remove"
                    enabled: field.option.min === undefined || field.value > field.option.min
                    onClicked: root.optionChosen(field.option.key, field.value - 1)
                }

                Txt {
                    anchors.centerIn: parent
                    text: field.value
                    font.pixelSize: Theme.fontSmall + 1
                    font.weight: Font.Bold
                }

                StepButton {
                    anchors.right: parent.right
                    icon: "add"
                    enabled: field.option.max === undefined || field.value < field.option.max
                    onClicked: root.optionChosen(field.option.key, field.value + 1)
                }
            }
        }
    }

    Component {
        id: choice

        Labelled {
            id: field

            readonly property var option: parent.modelData
            readonly property string value: parent.value

            label: option.label

            Segmented {
                height: 32
                width: implicitWidth
                options: field.option.choices
                currentKey: field.value
                onSelected: key => root.optionChosen(field.option.key, key)
            }
        }
    }

    component Labelled: Row {
        property alias label: caption.text

        spacing: 8

        Txt {
            id: caption
            anchors.verticalCenter: parent.verticalCenter
            color: Theme.textMuted
            font.pixelSize: 11
            font.weight: Font.ExtraBold
            font.letterSpacing: 1.3
            font.capitalization: Font.AllUppercase
        }
    }

    component StepButton: IconButton {
        implicitWidth: 32
        implicitHeight: 32
        iconSize: 16
        opacity: enabled ? 1 : 0.35
    }
}
