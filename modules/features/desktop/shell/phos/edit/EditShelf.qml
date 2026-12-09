pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components

Card {
    id: root

    required property real sceneWidth
    required property real sceneHeight
    required property var barAbsences

    property bool resetArmed: false

    readonly property var tabs: [
        { key: "presets", label: "PRESETS", icon: "bookmarks", content: presetsTab, hint: "A preset is the whole look: style, palette, bar, widgets and wallpaper" },
        { key: "style", label: "STYLE", icon: "palette", content: styleTab, hint: "Shapes and type come from the style, colours from one of its palettes" },
        { key: "bar", label: "BAR", icon: "toolbar", content: barTab, hint: "Drag between zones, click for faces and options", reset: () => Look.resetBar() },
        { key: "widgets", label: "WIDGETS", icon: "widgets", content: widgetsTab, hint: "Drag to place, click for faces and options", reset: () => Look.resetWidgets() }
    ]
    readonly property var tab: tabs.find(candidate => candidate.key === Shell.editTab) ?? tabs[0]

    implicitHeight: column.implicitHeight + 28
    height: implicitHeight

    MouseArea { anchors.fill: parent }

    Timer {
        id: resetDisarm
        interval: 2600
        onTriggered: root.resetArmed = false
    }

    ColumnLayout {
        id: column
        anchors { fill: parent; margins: 14 }
        spacing: 12

        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Segmented {
                Layout.preferredWidth: 460
                Layout.preferredHeight: 36
                options: root.tabs
                currentKey: root.tab.key
                onSelected: key => {
                    root.resetArmed = false;
                    Shell.editTab = key;
                }
            }

            Txt {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                text: root.tab.hint
                color: Theme.textFaint
                font.pixelSize: Theme.fontSmall
            }

            ShelfButton {
                icon: "undo"
                enabled: Look.canUndo
                onClicked: Look.undo()
            }

            ShelfButton {
                icon: "redo"
                enabled: Look.canRedo
                onClicked: Look.redo()
            }

            ShelfButton {
                visible: root.tab.reset !== undefined
                icon: "restart_alt"
                label: root.resetArmed ? "SURE?" : "RESET"
                active: root.resetArmed
                tint: Theme.error
                activeInk: "#ffffff"
                onClicked: {
                    root.resetArmed = !root.resetArmed;
                    if (root.resetArmed) {
                        resetDisarm.restart();
                        return;
                    }
                    resetDisarm.stop();
                    Edit.clearSelection();
                    root.tab.reset();
                }
            }

            ShelfButton {
                visible: root.tab.key === "widgets"
                icon: Look.allWidgetsLocked ? "lock" : "lock_open"
                label: "LOCK ALL"
                active: Look.allWidgetsLocked
                tint: Theme.warning
                activeInk: "#191919"
                onClicked: Look.setAllWidgetsLocked(!Look.allWidgetsLocked)
            }

            ShelfButton {
                icon: "check"
                label: "DONE"
                active: true
                onClicked: Shell.active = ""
            }
        }

        Loader {
            Layout.fillWidth: true
            Layout.preferredHeight: 148
            sourceComponent: root.tab.content
        }
    }

    Component {
        id: presetsTab
        EditPresetsTab {
            sceneWidth: root.sceneWidth
            sceneHeight: root.sceneHeight
        }
    }

    Component {
        id: styleTab
        EditStyleTab {}
    }

    Component {
        id: barTab
        EditBarTab {
            absences: root.barAbsences
        }
    }

    Component {
        id: widgetsTab
        EditWidgetsTab {}
    }

    component ShelfButton: Clickable {
        id: button

        property string icon
        property string label
        property bool active: false
        property color tint: Theme.accent
        property color activeInk: Theme.accentText
        readonly property color ink: active ? activeInk : Theme.text

        implicitWidth: buttonRow.implicitWidth + 26
        implicitHeight: 36
        opacity: enabled ? 1 : 0.45
        restColor: Theme.surfaceHigh
        highlighted: active
        highlightColor: tint
        showBorder: Theme.borderWidth > 1
        tactileShadow: Theme.hardShadow > 0

        Row {
            id: buttonRow
            anchors.centerIn: parent
            spacing: 6

            Icon {
                anchors.verticalCenter: parent.verticalCenter
                name: button.icon
                size: 17
                filled: button.active
                color: button.ink
            }

            Txt {
                visible: button.label !== ""
                anchors.verticalCenter: parent.verticalCenter
                text: button.label
                color: button.ink
                font.pixelSize: Theme.fontSmall
                font.weight: Font.ExtraBold
                font.letterSpacing: 0.8
            }
        }
    }
}
