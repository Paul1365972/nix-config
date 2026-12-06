pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import qs.theme
import qs.services
import qs.components

RowLayout {
    id: root

    property string armedPreset: ""
    property string savedPreset: ""

    function save(): void {
        DesktopLayout.savePreset(nameField.text);
        nameField.text = "";
    }

    spacing: 16

    Timer {
        id: disarm
        interval: 2600
        onTriggered: root.armedPreset = ""
    }

    Timer {
        id: savedFlash
        interval: 1400
        onTriggered: root.savedPreset = ""
    }

    ColumnLayout {
        Layout.alignment: Qt.AlignTop
        Layout.preferredWidth: 290
        Layout.maximumWidth: 290
        spacing: 8

        SectionTag { Layout.fillWidth: true; text: "New preset" }

        Field {
            id: nameField
            Layout.fillWidth: true
            implicitHeight: 38
            icon: "bookmark_add"
            placeholder: `${Theme.rice.name} look`
            onAccepted: root.save()
        }

        PresetButton {
            Layout.fillWidth: true
            implicitHeight: 36
            icon: "save"
            label: "Save Preset"
            highlighted: true
            tactileShadow: Theme.hardShadow > 0
            onClicked: root.save()
        }
    }

    ListView {
        id: list
        Layout.fillWidth: true
        Layout.fillHeight: true
        orientation: ListView.Horizontal
        spacing: 10
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: DesktopLayout.presets

        WheelHandler {
            onWheel: event => {
                const delta = event.angleDelta.y !== 0 ? event.angleDelta.y : event.angleDelta.x;
                list.contentX = Math.max(0, Math.min(Math.max(0, list.contentWidth - list.width), list.contentX - delta));
            }
        }

        Txt {
            visible: list.count === 0
            anchors.centerIn: parent
            text: "No presets yet. Save the current look to wear it again later."
            color: Theme.textFaint
        }

        delegate: MouseArea {
            id: presetCard

            required property var modelData
            readonly property bool armed: root.armedPreset === modelData.id
            readonly property var presetRice: Theme.rices.find(candidate => candidate.key === modelData.rice) ?? Theme.rices[0]
            readonly property bool isSekai: presetRice.key === "sekaipop"
            readonly property var group: Theme.sekaiGroups.find(candidate => candidate.key === modelData.group) ?? Theme.sekaiGroups[0]
            readonly property var tints: isSekai ? [group.a, group.b] : [presetRice.accent, presetRice.secondary]
            readonly property string summary: isSekai
                ? `${presetRice.name} · ${group.shortName} · ${modelData.dark ? "Dark" : "Light"}`
                : presetRice.name

            width: 286
            height: list.height
            acceptedButtons: Qt.RightButton
            onClicked: {
                const id = modelData.id;
                if (armed) {
                    disarm.stop();
                    root.armedPreset = "";
                    DesktopLayout.deletePreset(id);
                } else {
                    root.armedPreset = id;
                    disarm.restart();
                }
            }

            Box {
                anchors.fill: parent
                radius: Theme.radius
                color: Theme.surfaceHigh
                border.width: presetCard.armed ? 2 : Math.max(1, Theme.borderWidth)
                border.color: presetCard.armed ? Theme.error : Theme.outline
            }

            ClippingRectangle {
                id: thumbnail
                x: 8
                y: 8
                width: 78
                height: parent.height - 16
                radius: Math.max(4, Theme.radius - 6)
                color: presetCard.isSekai ? presetCard.group.banner : presetCard.presetRice.background

                Image {
                    anchors.fill: parent
                    visible: presetCard.modelData.wallpaper !== ""
                    source: presetCard.modelData.wallpaper ? `file://${presetCard.modelData.wallpaper}` : ""
                    sourceSize: Qt.size(160, 230)
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                }

                Row {
                    anchors { left: parent.left; bottom: parent.bottom; margins: 6 }
                    spacing: -4

                    Repeater {
                        model: presetCard.tints

                        Rectangle {
                            required property var modelData

                            width: 16
                            height: 16
                            radius: 8
                            color: modelData
                            border.width: 1.5
                            border.color: "#ffffff"
                        }
                    }
                }
            }

            ColumnLayout {
                anchors { left: thumbnail.right; right: parent.right; top: parent.top; bottom: parent.bottom; margins: 10 }
                spacing: 3

                Txt {
                    Layout.fillWidth: true
                    text: presetCard.modelData.name
                    font.weight: Font.Bold
                }

                Txt {
                    Layout.fillWidth: true
                    text: presetCard.summary
                    color: Theme.textMuted
                    font.pixelSize: Theme.fontSmall
                }

                Item { Layout.fillHeight: true }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    PresetButton {
                        Layout.fillWidth: true
                        icon: "checkroom"
                        label: "Wear"
                        highlighted: true
                        onClicked: {
                            Theme.switchTo(presetCard.modelData.rice);
                            DesktopLayout.applyPreset(presetCard.modelData.id);
                        }
                    }

                    PresetButton {
                        Layout.fillWidth: true
                        icon: root.savedPreset === presetCard.modelData.id ? "check" : "save_as"
                        label: root.savedPreset === presetCard.modelData.id ? "Saved" : "Save Over"
                        onClicked: {
                            const id = presetCard.modelData.id;
                            DesktopLayout.overwritePreset(id);
                            root.savedPreset = id;
                            savedFlash.restart();
                        }
                    }
                }

                Txt {
                    Layout.fillWidth: true
                    text: presetCard.armed ? "Right-click again to delete" : "Right-click twice to delete"
                    color: presetCard.armed ? Theme.error : Theme.textFaint
                    font.pixelSize: Theme.fontSmall - 2
                    font.weight: presetCard.armed ? Font.Bold : Font.Normal
                }
            }
        }
    }

    component PresetButton: Clickable {
        id: button

        property string icon
        property string label
        readonly property color ink: highlighted ? Theme.accentText : Theme.text

        implicitWidth: buttonRow.implicitWidth + 18
        implicitHeight: 28
        restColor: Qt.alpha(Theme.text, 0.08)
        showBorder: Theme.borderWidth > 1

        Row {
            id: buttonRow
            anchors.centerIn: parent
            spacing: 5

            Icon {
                anchors.verticalCenter: parent.verticalCenter
                name: button.icon
                size: 15
                color: button.ink
            }

            Txt {
                anchors.verticalCenter: parent.verticalCenter
                text: button.label
                color: button.ink
                font.pixelSize: Theme.fontSmall
                font.weight: Font.Bold
            }
        }
    }
}
