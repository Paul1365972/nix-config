pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components
import "../services/DisplayMath.js" as DisplayMath
import "../services/DisplayLayouts.js" as DisplayLayouts

Overlay {
    id: root

    property var edited: null
    property string chosenName: ""

    readonly property var layout: edited ?? Displays.layout
    readonly property var monitors: Displays.monitors
    readonly property var outputs: layout ? DisplayLayouts.outputs(layout, monitors) : []
    readonly property string mode: layout ? DisplayLayouts.modeOf(layout, monitors) : "extend"
    readonly property bool dirty: edited !== null && !DisplayLayouts.sameOutputs(outputs, Displays.outputs)
    readonly property var lit: outputs.filter(candidate => !candidate.disabled)
    readonly property var output: lit.find(candidate => candidate.name === chosenName) ?? lit[0] ?? null
    readonly property var monitor: monitors.find(candidate => candidate.name === output?.name) ?? null
    readonly property var size: output ? DisplayMath.logicalSize(output) : ({ width: 0, height: 0 })
    readonly property bool mirroring: output !== null && output.mirror !== ""
    readonly property string note: {
        if (Displays.failure !== "")
            return Displays.failure;
        if (dirty)
            return "Apply to try these settings. They revert unless you keep them.";
        return Displays.hasSaved ? "Remembered for this set of displays." : "Using the defaults for this set of displays.";
    }

    function nameOf(name: string): string {
        const described = monitors.find(candidate => candidate.name === name);
        return described ? DisplayLayouts.displayName(described) : name;
    }

    function change(patch: var): void {
        edited = DisplayLayouts.withSpec(layout, monitors, output.name, patch);
    }

    function setResolution(width: int, height: int): void {
        change({
            width: width,
            height: height,
            refresh: DisplayMath.closestRate(monitor.modes, width, height, output.refresh),
            scale: DisplayMath.nearestScale(width, height, output.scale)
        });
    }

    function apply(): void {
        if (!dirty)
            return;
        Displays.apply(layout);
        Shell.active = "";
    }

    name: "displays"
    Component.onCompleted: Displays.refresh()

    Card {
        anchors.centerIn: parent
        width: 900
        height: content.implicitHeight + 44
        focus: true
        Keys.onReturnPressed: root.apply()
        Keys.onEnterPressed: root.apply()
        Keys.onTabPressed: {
            const index = root.lit.indexOf(root.output);
            root.chosenName = root.lit[(index + 1) % root.lit.length]?.name ?? "";
        }

        MouseArea { anchors.fill: parent }

        ColumnLayout {
            id: content
            anchors { fill: parent; margins: 22 }
            spacing: 14

            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Icon {
                    name: "desktop_windows"
                    size: 24
                    color: Theme.accentInk
                }

                Txt {
                    Layout.fillWidth: true
                    text: "Displays"
                    font.pixelSize: Theme.fontTitle + 2
                    font.weight: Font.Bold
                }
            }

            GridLayout {
                visible: Displays.modes.length > 0
                Layout.fillWidth: true
                columns: 2
                columnSpacing: 16
                rowSpacing: 10

                Caption { text: "Mode" }
                Choices {
                    options: Displays.modes.map(candidate => ({ key: candidate.key, label: candidate.label }))
                    current: root.mode
                    onChosen: key => root.edited = DisplayLayouts.withMode(root.layout, key)
                }

                Caption {
                    visible: root.mode === "mirror"
                    text: "Sized for"
                }
                Choices {
                    visible: root.mode === "mirror"
                    options: root.monitors.map(candidate => ({ key: candidate.name, label: DisplayLayouts.displayName(candidate) }))
                    current: root.layout ? DisplayLayouts.sourceOf(root.layout, root.monitors) : ""
                    detail: "The others letterbox its picture"
                    onChosen: key => root.edited = DisplayLayouts.withSource(root.layout, key)
                }
            }

            DisplaysStage {
                id: stage
                Layout.fillWidth: true
                Layout.preferredHeight: 300
                visible: root.output !== null
                monitors: root.monitors
                outputs: root.outputs
                selectedName: root.output?.name ?? ""
                onSelected: name => root.chosenName = name
                onDropped: (name, x, y) => root.edited = DisplayLayouts.arranged(root.layout, root.monitors, name, x, y, stage.pull)
            }

            ColumnLayout {
                visible: root.output === null
                Layout.fillWidth: true
                Layout.topMargin: 30
                Layout.bottomMargin: 30
                spacing: 6

                Icon {
                    Layout.alignment: Qt.AlignHCenter
                    name: "desktop_access_disabled"
                    size: 40
                    color: Theme.textFaint
                }

                Txt {
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    text: Displays.loaded ? "Hyprland reports no displays" : "Asking Hyprland for the displays…"
                    color: Theme.textMuted
                }
            }

            Flow {
                visible: root.output !== null
                Layout.fillWidth: true
                spacing: 8

                Repeater {
                    model: root.outputs

                    Chip {
                        required property var modelData
                        readonly property var described: root.monitors.find(candidate => candidate.name === modelData.name)

                        icon: modelData.disabled ? "desktop_access_disabled" : modelData.mirror !== "" ? "screen_share" : described?.builtIn ? "laptop_mac" : "desktop_windows"
                        label: `${modelData.name} · ${described?.title ?? ""}`
                        highlighted: modelData.name === root.output.name
                        enabled: !modelData.disabled
                        onClicked: root.chosenName = modelData.name
                    }
                }
            }

            GridLayout {
                visible: root.output !== null
                Layout.fillWidth: true
                columns: 2
                columnSpacing: 16
                rowSpacing: 10

                Caption { text: "Resolution" }
                Choices {
                    options: DisplayMath.resolutions(root.monitor?.modes ?? [], 8)
                    current: `${root.output?.width}x${root.output?.height}`
                    detail: root.mirroring ? `Shows the picture of the ${root.nameOf(root.output.mirror)}` : ""
                    onChosen: key => {
                        const picked = options.find(option => option.key === key);
                        root.setResolution(picked.width, picked.height);
                    }
                }

                Caption { text: "Refresh rate" }
                Choices {
                    options: DisplayMath.rates(root.monitor?.modes ?? [], root.output?.width ?? 0, root.output?.height ?? 0)
                    current: (root.output?.refresh ?? 0).toFixed(2)
                    onChosen: key => root.change({ refresh: Number(key) })
                }

                Caption {
                    visible: !root.mirroring
                    text: "Scale"
                }
                Choices {
                    visible: !root.mirroring
                    options: DisplayMath.scales(root.output?.width ?? 0, root.output?.height ?? 0, root.output?.scale ?? 1)
                    current: DisplayMath.scaleKey(root.output?.scale ?? 1)
                    detail: `Looks like ${root.size.width} × ${root.size.height}`
                    onChosen: key => root.change({ scale: Number(key) })
                }

                Caption { text: "Rotation" }
                Choices {
                    options: DisplayMath.rotations
                    current: String(root.output?.transform ?? 0)
                    onChosen: key => root.change({ transform: Number(key) })
                }
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.topMargin: 4
                spacing: 8

                Chip {
                    icon: "restart_alt"
                    label: "Reset"
                    enabled: Displays.hasSaved
                    onClicked: {
                        root.edited = null;
                        Displays.reset();
                    }
                }

                Txt {
                    Layout.fillWidth: true
                    text: root.note
                    color: Displays.failure !== "" ? Theme.error : Theme.textMuted
                    font.pixelSize: Theme.fontSmall
                }

                Chip {
                    icon: "undo"
                    label: "Undo"
                    enabled: root.dirty
                    onClicked: root.edited = null
                }

                Chip {
                    icon: "check"
                    label: "Apply"
                    enabled: root.dirty
                    highlighted: root.dirty
                    tactileShadow: Theme.hardShadow > 0
                    onClicked: root.apply()
                }
            }
        }
    }

    component Caption: Txt {
        Layout.alignment: Qt.AlignTop
        Layout.topMargin: 8
        Layout.preferredWidth: 96
        color: Theme.textMuted
        font.pixelSize: Theme.fontSmall
        font.weight: Font.DemiBold
    }

    component Choices: Flow {
        id: choices

        property var options: []
        property string current
        property string detail

        signal chosen(string key)

        Layout.fillWidth: true
        spacing: 6

        Repeater {
            model: choices.options

            Chip {
                required property var modelData

                label: modelData.label
                highlighted: modelData.key === choices.current
                onClicked: choices.chosen(modelData.key)
            }
        }

        Txt {
            visible: choices.detail !== ""
            height: 34
            leftPadding: 6
            text: choices.detail
            color: Theme.textFaint
            font.pixelSize: Theme.fontSmall
        }
    }
}
