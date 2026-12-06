pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import qs.theme
import qs.services
import qs.components

Overlay {
    id: root

    property var sections: []
    readonly property int columnCount: width > 1100 ? 3 : 2
    readonly property var columns: arrange(sections, columnCount)

    readonly property var modifiers: [
        { mask: 64, label: "Super", accented: true },
        { mask: 4, label: "Ctrl" },
        { mask: 8, label: "Alt" },
        { mask: 1, label: "Shift" }
    ]
    readonly property var keys: ({
        "return": { icons: ["keyboard_return"] },
        "left": { icons: ["arrow_back"] },
        "right": { icons: ["arrow_forward"] },
        "up": { icons: ["arrow_upward"] },
        "down": { icons: ["arrow_downward"] },
        "space": { label: "Space" },
        "tab": { label: "Tab" },
        "escape": { label: "Esc" },
        "print": { label: "Print" },
        "slash": { label: "/" },
        "backslash": { label: "\\" },
        "grave": { label: "`" },
        "mouse:272": { icons: ["left_click"], label: "Drag" },
        "mouse:273": { icons: ["right_click"], label: "Drag" },
        "xf86audioraisevolume": { icons: ["volume_up"] },
        "xf86audiolowervolume": { icons: ["volume_down"] },
        "xf86audiomute": { icons: ["volume_off"] },
        "xf86audiomicmute": { icons: ["mic_off"] },
        "xf86monbrightnessup": { icons: ["brightness_high"] },
        "xf86monbrightnessdown": { icons: ["brightness_low"] },
        "xf86audioplay": { icons: ["play_arrow"] },
        "xf86audiopause": { icons: ["pause"] },
        "xf86audioprev": { icons: ["skip_previous"] },
        "xf86audionext": { icons: ["skip_next"] }
    })

    function group(binds: var): var {
        const grouped = [];
        for (const bind of binds.filter(candidate => candidate.has_description)) {
            const separator = bind.description.indexOf(": ");
            const title = separator < 0 ? "Other" : bind.description.slice(0, separator);
            const label = separator < 0 ? bind.description : bind.description.slice(separator + 2);
            const section = grouped.find(candidate => candidate.title === title) ?? grouped[grouped.push({ title, rows: [] }) - 1];
            const row = section.rows.find(candidate => candidate.label === label) ?? section.rows[section.rows.push({ label, chords: [] }) - 1];
            const chord = row.chords.find(candidate => candidate.mask === bind.modmask) ?? row.chords[row.chords.push({ mask: bind.modmask, keys: [] }) - 1];
            chord.keys.push(bind.key);
        }
        return grouped.map(section => ({
            title: section.title,
            rows: section.rows.map(row => ({ label: row.label, chords: row.chords.map(chord => capsOf(chord)) }))
        }));
    }

    function capsOf(chord: var): var {
        const held = modifiers.filter(modifier => chord.mask & modifier.mask);
        const pressed = collapse(chord.keys);
        return [...held, ...pressed.map((cap, index) => Object.assign({ alternative: index > 0 }, cap))];
    }

    function collapse(names: var): var {
        const lowered = names.map(name => name.toLowerCase());
        const directions = ["left", "up", "down", "right"];
        if (lowered.length === directions.length && directions.every(direction => lowered.includes(direction)))
            return [{ icons: ["arrow_back", "arrow_upward", "arrow_downward", "arrow_forward"] }];
        if (lowered.length === 2 && lowered.includes("mouse_up") && lowered.includes("mouse_down"))
            return [{ icons: ["mouse"], label: "Scroll" }];
        if (names.length > 2 && names.every(name => /^[0-9]$/.test(name)))
            return [{ label: `${names[0]} … ${names[names.length - 1]}` }];
        return names.map((name, index) => keys[lowered[index]] ?? { label: name.length === 1 ? name.toUpperCase() : name });
    }

    function arrange(list: var, count: int): var {
        const weight = section => section.rows.reduce((sum, row) => sum + row.chords.length, 2);
        const target = list.reduce((sum, section) => sum + weight(section), 0) / count;
        const arranged = [[]];
        let filled = 0;
        for (const section of list) {
            if (filled > 0 && filled + weight(section) / 2 > target && arranged.length < count) {
                arranged.push([]);
                filled = 0;
            }
            arranged[arranged.length - 1].push(section);
            filled += weight(section);
        }
        return arranged;
    }

    name: "shortcuts"

    Process {
        running: true
        command: ["hyprctl", "binds", "-j"]
        stdout: StdioCollector {
            onStreamFinished: root.sections = root.group(JSON.parse(text))
        }
    }

    Card {
        anchors.centerIn: parent
        width: Math.min(root.columnCount * 380 + 48, parent.width - 64)
        height: column.implicitHeight + 48
        radius: Theme.radiusLarge

        MouseArea { anchors.fill: parent }

        ColumnLayout {
            id: column
            anchors.fill: parent
            anchors.margins: 24
            spacing: 18

            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                Icon { name: "keyboard"; size: 28; color: Theme.accentInk }
                Txt { Layout.fillWidth: true; text: "Shortcuts"; font.pixelSize: Theme.fontHeadline; font.weight: Font.DemiBold }
                IconButton { icon: "close"; onClicked: Shell.active = "" }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 36

                Repeater {
                    model: root.columns

                    ColumnLayout {
                        id: sectionColumn
                        required property var modelData

                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        Layout.alignment: Qt.AlignTop
                        spacing: 22

                        Repeater {
                            model: sectionColumn.modelData

                            ColumnLayout {
                                id: section
                                required property var modelData

                                Layout.fillWidth: true
                                spacing: 4

                                Txt {
                                    Layout.bottomMargin: 4
                                    text: section.modelData.title
                                    color: Theme.accentInk
                                    font.pixelSize: Theme.fontSmall
                                    font.weight: Font.DemiBold
                                    font.letterSpacing: 1.4
                                    font.capitalization: Font.AllUppercase
                                }

                                Repeater {
                                    model: section.modelData.rows

                                    RowLayout {
                                        id: row
                                        required property var modelData

                                        Layout.fillWidth: true
                                        Layout.minimumHeight: 30
                                        spacing: 16

                                        Txt {
                                            Layout.fillWidth: true
                                            Layout.alignment: Qt.AlignTop
                                            Layout.preferredHeight: 28
                                            text: row.modelData.label
                                            color: Theme.textMuted
                                        }

                                        ColumnLayout {
                                            Layout.alignment: Qt.AlignTop | Qt.AlignRight
                                            spacing: 4

                                            Repeater {
                                                model: row.modelData.chords

                                                Chord {
                                                    required property var modelData
                                                    Layout.alignment: Qt.AlignRight
                                                    caps: modelData
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    component Chord: Row {
        id: chord
        property var caps: []

        spacing: 4

        Repeater {
            model: chord.caps

            Row {
                id: entry
                required property var modelData

                spacing: 4

                Txt {
                    visible: entry.modelData.alternative ?? false
                    height: 26
                    text: "or"
                    color: Theme.textFaint
                    font.pixelSize: Theme.fontSmall
                }

                Keycap {
                    label: entry.modelData.label ?? ""
                    icons: entry.modelData.icons ?? []
                    accented: entry.modelData.accented ?? false
                }
            }
        }
    }

    component Keycap: Box {
        id: keycap
        property string label
        property var icons: []
        property bool accented: false
        readonly property color ink: accented ? Theme.accentText : Theme.text

        implicitWidth: Math.max(implicitHeight, glyphs.implicitWidth + 16)
        implicitHeight: 28
        radius: Theme.radiusSmall
        color: accented ? Theme.frame : Theme.outline

        Box {
            anchors { fill: parent; bottomMargin: 2 }
            radius: keycap.radius
            color: keycap.accented ? Theme.accent : Theme.surfaceHigh
            border.width: Theme.borderWidth > 1 ? 1.5 : 0
            border.color: Theme.frame

            Row {
                id: glyphs
                anchors.centerIn: parent
                spacing: 3

                Repeater {
                    model: keycap.icons

                    Icon {
                        required property string modelData
                        name: modelData
                        size: 16
                        color: keycap.ink
                    }
                }

                Txt {
                    visible: text !== ""
                    text: keycap.label
                    color: keycap.ink
                    font.pixelSize: Theme.fontSmall
                    font.weight: Font.Medium
                }
            }
        }
    }
}
