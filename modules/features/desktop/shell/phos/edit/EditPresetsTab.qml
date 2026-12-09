pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components

RowLayout {
    id: root

    required property real sceneWidth
    required property real sceneHeight

    property string armedPreset: ""

    readonly property string presetName: Look.preset?.name ?? "Unsaved look"

    function save(): void {
        Look.saveAs(nameField.text);
        nameField.text = "";
    }

    spacing: 14

    Timer {
        id: disarm
        interval: 2600
        onTriggered: root.armedPreset = ""
    }

    ColumnLayout {
        Layout.alignment: Qt.AlignTop
        Layout.preferredWidth: 240
        Layout.maximumWidth: 240
        spacing: 8

        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Txt {
                text: "WEARING"
                color: Theme.textMuted
                font.pixelSize: 11
                font.weight: Font.ExtraBold
                font.letterSpacing: 1.3
            }

            Txt {
                Layout.fillWidth: true
                text: root.presetName
                font.weight: Font.Bold
            }

            Tag {
                visible: Look.modified
                text: "EDITED"
                color: Theme.warning
                ink: "#191919"
            }
        }

        Field {
            id: nameField
            Layout.fillWidth: true
            implicitHeight: 38
            icon: "bookmark_add"
            placeholder: "Name this look"
            autoFocus: false
            onAccepted: root.save()
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Chip {
                Layout.fillWidth: true
                icon: "save"
                label: "Save preset"
                highlighted: true
                tactileShadow: Theme.hardShadow > 0
                onClicked: root.save()
            }

            Chip {
                icon: "settings_backup_restore"
                label: "Revert"
                enabled: Look.modified && Look.preset !== null
                onClicked: Look.applyPreset(Look.preset.id)
            }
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
        model: Look.presets

        readonly property int wornIndex: Look.presets.findIndex(candidate => candidate.id === Look.current.presetId)

        function revealWorn(): void {
            if (wornIndex >= 0 && wornIndex < count)
                positionViewAtIndex(wornIndex, ListView.Contain);
        }

        onWornIndexChanged: revealWorn()
        onContentWidthChanged: revealWorn()

        WheelHandler {
            onWheel: event => {
                const delta = event.angleDelta.y !== 0 ? event.angleDelta.y : event.angleDelta.x;
                list.contentX = Math.max(0, Math.min(Math.max(0, list.contentWidth - list.width), list.contentX - delta));
            }
        }

        delegate: Clickable {
            id: card

            required property var modelData
            readonly property bool worn: modelData.id === Look.current.presetId
            readonly property bool edited: worn && Look.modified
            readonly property bool armed: root.armedPreset === modelData.id
            readonly property real previewHeight: height - 42

            width: Math.round(previewHeight * root.sceneWidth / root.sceneHeight) + 12
            height: list.height
            radius: Theme.radius
            restColor: Theme.surfaceHigh
            showBorder: Theme.borderWidth > 1
            onClicked: Look.applyPreset(modelData.id)

            LookPreview {
                id: preview
                x: 6
                y: 6
                width: parent.width - 12
                height: card.previewHeight
                radius: Math.max(2, Theme.radius - 5)
                parts: card.modelData
                sceneWidth: root.sceneWidth
                border.width: card.worn ? 2 : 1
                border.color: card.worn ? Theme.accentInk : Theme.outline
            }

            Tag {
                visible: card.worn
                x: preview.x + preview.width - width - 5
                y: card.modelData.bar.edge === "top" ? preview.y + preview.height - height - 5 : preview.y + 5
                text: card.edited ? "EDITED" : "WEARING"
                color: card.edited ? Theme.warning : Theme.accent
                ink: card.edited ? "#191919" : Theme.accentText
            }

            RowLayout {
                anchors { left: parent.left; right: parent.right; bottom: parent.bottom; leftMargin: 10; rightMargin: 6 }
                height: 36
                spacing: 2

                Txt {
                    Layout.fillWidth: true
                    text: card.armed ? "Delete?" : card.modelData.name
                    color: card.armed ? Theme.error : Theme.text
                    font.pixelSize: Theme.fontSmall + 1
                    font.weight: Font.Bold
                }

                Icon {
                    visible: card.modelData.builtIn === true
                    Layout.rightMargin: 4
                    name: "lock"
                    size: 14
                    color: Theme.textFaint
                }

                IconButton {
                    visible: card.modelData.builtIn !== true
                    implicitWidth: 26
                    implicitHeight: 26
                    icon: "save_as"
                    iconSize: 15
                    iconColor: Theme.textMuted
                    onClicked: Look.overwrite(card.modelData.id)
                }

                IconButton {
                    visible: card.modelData.builtIn !== true
                    implicitWidth: 26
                    implicitHeight: 26
                    icon: card.armed ? "delete_forever" : "delete"
                    iconSize: 15
                    filled: card.armed
                    iconColor: card.armed ? Theme.error : Theme.textMuted
                    onClicked: {
                        if (card.armed) {
                            disarm.stop();
                            root.armedPreset = "";
                            Look.remove(card.modelData.id);
                        } else {
                            root.armedPreset = card.modelData.id;
                            disarm.restart();
                        }
                    }
                }
            }
        }
    }

    component Tag: Rectangle {
        property alias text: label.text
        property alias ink: label.color

        implicitWidth: label.implicitWidth + 12
        implicitHeight: 18
        radius: Theme.look.pills ? 9 : Theme.radiusSmall

        Txt {
            id: label
            anchors.centerIn: parent
            font.pixelSize: 9
            font.weight: Font.ExtraBold
            font.letterSpacing: 0.8
        }
    }
}
