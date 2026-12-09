pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components
import "../services/DisplayLayouts.js" as DisplayLayouts

Overlay {
    id: root

    property int current: Math.max(0, Displays.modes.findIndex(candidate => candidate.key === Displays.mode))
    property point rest: Qt.point(-1, -1)
    property bool pointing: false

    readonly property var modes: Displays.modes
    readonly property var monitors: Displays.monitors
    readonly property var externals: monitors.filter(monitor => !monitor.builtIn)
    readonly property string sourceName: {
        const name = Displays.layout ? DisplayLayouts.sourceOf(Displays.layout, monitors) : "";
        return mention(monitors.find(monitor => monitor.name === name));
    }

    function mention(monitor: var): string {
        if (!monitor)
            return "";
        return monitor.builtIn ? "the laptop screen" : monitor.title;
    }

    function listed(names: var): string {
        return names.length < 2 ? (names[0] ?? "") : `${names.slice(0, -1).join(", ")} and ${names[names.length - 1]}`;
    }

    function explain(key: string): string {
        const outside = listed(externals.map(mention));
        const several = externals.length > 1;
        if (key === "laptop")
            return `Only the laptop screen stays on, ${outside} ${several ? "turn" : "turns"} off.`;
        if (key === "mirror")
            return `Every display shows the same picture, sized for ${sourceName}.`;
        if (key === "external")
            return `Only ${outside} ${several ? "stay" : "stays"} on. Keep it within ${Displays.confirmSeconds} seconds or the laptop screen comes back.`;
        return "One desktop stretches across every display.";
    }

    function choose(index: int): void {
        const picked = modes[index];
        if (!picked)
            return;
        Shell.active = "";
        Displays.choose(picked.key);
    }

    function pointed(position: point): bool {
        if (rest.x < 0)
            rest = position;
        pointing = pointing || Math.hypot(position.x - rest.x, position.y - rest.y) > 4;
        return pointing;
    }

    name: "displayMode"
    Component.onCompleted: Displays.refresh()

    Item {
        anchors.fill: parent
        focus: true
        Keys.onPressed: event => {
            const digit = event.key - Qt.Key_1;
            if (digit >= 0 && digit < root.modes.length)
                root.choose(digit);
            else if (event.key === Qt.Key_Left || event.key === Qt.Key_H || event.key === Qt.Key_Backtab)
                root.current = (root.current + root.modes.length - 1) % Math.max(1, root.modes.length);
            else if (event.key === Qt.Key_Right || event.key === Qt.Key_L || event.key === Qt.Key_Tab)
                root.current = (root.current + 1) % Math.max(1, root.modes.length);
            else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space)
                root.choose(root.current);
            else
                return;
            event.accepted = true;
        }
    }

    Card {
        anchors.centerIn: parent
        width: Math.max(layout.implicitWidth, 420) + 44
        height: layout.implicitHeight + 40

        MouseArea { anchors.fill: parent }

        ColumnLayout {
            id: layout
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: 22; topMargin: 20 }
            spacing: 16

            RowLayout {
                visible: root.modes.length > 0
                Layout.alignment: Qt.AlignHCenter
                spacing: 12

                Repeater {
                    model: root.modes

                    ColumnLayout {
                        id: option

                        required property var modelData
                        required property int index
                        readonly property bool selected: root.current === index
                        readonly property bool active: Displays.mode === modelData.key

                        spacing: 10

                        Clickable {
                            id: tile
                            Layout.preferredWidth: 156
                            Layout.preferredHeight: 112
                            radius: Theme.radiusLarge
                            restColor: Theme.surfaceHigh
                            highlighted: option.selected
                            showBorder: Theme.borderWidth > 1
                            tactileShadow: Theme.hardShadow > 0
                            onPositionChanged: mouse => {
                                if (root.pointed(mapToItem(null, mouse.x, mouse.y)))
                                    root.current = option.index;
                            }
                            onClicked: root.choose(option.index)

                            DisplayModePicture {
                                anchors.centerIn: parent
                                anchors.verticalCenterOffset: 4
                                mode: option.modelData.key
                                ink: option.selected ? Theme.accentText : Theme.accentInk
                                paper: option.selected ? Theme.accent : Theme.surfaceHigh
                                line: option.selected ? Qt.alpha(Theme.accentText, 0.5) : Theme.textFaint
                            }

                            Txt {
                                anchors { left: parent.left; top: parent.top; margins: 10 }
                                text: option.index + 1
                                color: option.selected ? Qt.alpha(Theme.accentText, 0.7) : Theme.textFaint
                                font.pixelSize: Theme.fontSmall
                                font.weight: Font.Bold
                            }
                        }

                        RowLayout {
                            Layout.alignment: Qt.AlignHCenter
                            spacing: 4

                            Icon {
                                visible: option.active
                                name: "check"
                                size: 16
                                color: Theme.accentInk
                            }

                            Txt {
                                text: option.modelData.label
                                color: option.selected ? Theme.text : Theme.textMuted
                                font.weight: option.selected ? Font.Bold : Font.Medium
                            }
                        }
                    }
                }
            }

            Txt {
                visible: root.modes.length > 0
                Layout.fillWidth: true
                Layout.preferredWidth: 0
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                elide: Text.ElideNone
                text: root.explain(root.modes[root.current]?.key ?? "")
                color: Theme.textMuted
            }

            ColumnLayout {
                visible: root.modes.length === 0
                Layout.fillWidth: true
                Layout.topMargin: 12
                spacing: 6

                Icon {
                    Layout.alignment: Qt.AlignHCenter
                    name: "cast"
                    size: 40
                    color: Theme.textFaint
                }

                Txt {
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    text: Displays.loaded ? "Only one display is connected" : "Asking Hyprland for the displays…"
                    font.weight: Font.Bold
                }

                Txt {
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    visible: Displays.loaded
                    text: "Plug in a projector or monitor to choose how to use it."
                    color: Theme.textMuted
                }
            }

            Chip {
                Layout.alignment: Qt.AlignRight
                icon: "tune"
                label: "Arrange displays"
                onClicked: Shell.open("displays", Shell.screen)
            }
        }
    }
}
