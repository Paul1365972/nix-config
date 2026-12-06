pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components

Card {
    id: root

    property bool resetArmed: false

    readonly property string riceKey: Theme.rice.key
    readonly property bool everythingLocked: DesktopLayout.allLocked(riceKey)
    readonly property var tabs: ({ widgets: widgetsTab, bar: barTab, theme: themeTab, presets: presetsTab })
    readonly property var hints: ({
        widgets: "Drag widgets on the stage, they snap to edges and to each other",
        bar: "Changes apply live to the bar on the stage",
        theme: "Every rice keeps its own layout and wallpaper",
        presets: "A preset stores rice, colours, wallpapers, bar edge and layout"
    })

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
                Layout.preferredWidth: 440
                Layout.preferredHeight: 36
                options: [
                    { key: "widgets", label: "WIDGETS", icon: "widgets" },
                    { key: "bar", label: "BAR", icon: "toolbar" },
                    { key: "theme", label: "THEME", icon: "palette" },
                    { key: "presets", label: "PRESETS", icon: "bookmarks" }
                ]
                currentKey: Shell.editTab
                onSelected: key => Shell.editTab = key
            }

            Txt {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                text: root.hints[Shell.editTab] ?? ""
                color: Theme.textFaint
                font.pixelSize: Theme.fontSmall
            }

            ShelfButton {
                icon: "restart_alt"
                label: root.resetArmed ? "SURE?" : "RESET"
                active: root.resetArmed
                tint: Theme.error
                activeInk: "#ffffff"
                onClicked: {
                    if (!root.resetArmed) {
                        root.resetArmed = true;
                        resetDisarm.restart();
                        return;
                    }
                    resetDisarm.stop();
                    root.resetArmed = false;
                    Edit.selectedWidget = "";
                    DesktopLayout.resetRice(root.riceKey);
                }
            }

            ShelfButton {
                icon: root.everythingLocked ? "lock" : "lock_open"
                label: "LOCK ALL"
                active: root.everythingLocked
                tint: Theme.warning
                activeInk: "#191919"
                onClicked: DesktopLayout.setAllLocked(root.riceKey, !root.everythingLocked)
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
            Layout.preferredHeight: 128
            sourceComponent: root.tabs[Shell.editTab] ?? widgetsTab
        }
    }

    Component {
        id: widgetsTab
        EditWidgetsTab {}
    }

    Component {
        id: barTab
        EditBarTab {}
    }

    Component {
        id: themeTab
        EditThemeTab {}
    }

    Component {
        id: presetsTab
        EditPresetsTab {}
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
