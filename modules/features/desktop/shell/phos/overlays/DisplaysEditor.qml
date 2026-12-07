pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components
import "../services/DisplayMath.js" as DisplayMath

Overlay {
    id: root

    property var edited: null
    property string chosenName: ""

    readonly property var specs: edited ?? Displays.liveSpecs
    readonly property bool dirty: edited !== null && !DisplayMath.sameSpecs(edited, Displays.liveSpecs)
    readonly property var spec: specs.find(candidate => candidate.name === chosenName) ?? specs[0] ?? null
    readonly property var monitor: Displays.monitors.find(candidate => candidate.name === spec?.name) ?? null
    readonly property var size: spec ? DisplayMath.logicalSize(spec) : ({ width: 0, height: 0 })
    readonly property int enabledCount: specs.filter(candidate => !candidate.disabled).length
    readonly property var mirrorTargets: specs.filter(candidate => candidate.name !== spec?.name && !candidate.disabled && candidate.mirror === "")
    readonly property string note: {
        if (Displays.failure !== "")
            return Displays.failure;
        if (dirty)
            return "Apply to try these settings. They revert unless you keep them.";
        return Displays.hasSaved ? "Remembered for this set of displays." : "Using the configured defaults for this set of displays.";
    }

    function change(patch: var): void {
        const name = spec.name;
        edited = DisplayMath.repack(specs.map(candidate => candidate.name === name ? Object.assign({}, candidate, patch) : candidate));
    }

    function setResolution(width: int, height: int): void {
        change({
            width: width,
            height: height,
            refresh: DisplayMath.closestRate(monitor.modes, width, height, spec.refresh),
            scale: DisplayMath.nearestScale(width, height, spec.scale)
        });
    }

    function apply(): void {
        if (!dirty)
            return;
        Displays.apply(specs);
        Shell.active = "";
    }

    name: "displays"
    Component.onCompleted: Displays.refresh()

    Card {
        anchors.centerIn: parent
        width: 900
        height: layout.implicitHeight + 44
        focus: true
        Keys.onReturnPressed: root.apply()
        Keys.onEnterPressed: root.apply()
        Keys.onTabPressed: {
            const index = root.specs.indexOf(root.spec);
            root.chosenName = root.specs[(index + 1) % root.specs.length]?.name ?? "";
        }

        MouseArea { anchors.fill: parent }

        ColumnLayout {
            id: layout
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
                    text: "Displays"
                    font.pixelSize: Theme.fontTitle + 2
                    font.weight: Font.Bold
                }

                Txt {
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignRight
                    text: "Drag a display to place it · Tab picks the next one"
                    color: Theme.textFaint
                    font.pixelSize: Theme.fontSmall
                }
            }

            DisplaysStage {
                id: stage
                Layout.fillWidth: true
                Layout.preferredHeight: 300
                visible: root.spec !== null
                monitors: Displays.monitors
                specs: root.specs
                selectedName: root.spec?.name ?? ""
                onSelected: name => root.chosenName = name
                onDropped: (name, x, y) => root.edited = DisplayMath.arrange(root.specs, name, x, y, stage.pull)
            }

            ColumnLayout {
                visible: root.spec === null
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
                visible: root.spec !== null
                Layout.fillWidth: true
                spacing: 8

                Repeater {
                    model: root.specs

                    Chip {
                        required property var modelData
                        readonly property var described: Displays.monitors.find(candidate => candidate.name === modelData.name)

                        icon: modelData.disabled ? "desktop_access_disabled" : modelData.mirror !== "" ? "screen_share" : described?.builtIn ? "laptop_mac" : "desktop_windows"
                        label: `${modelData.name} · ${described?.title ?? ""}`
                        highlighted: modelData.name === root.spec.name
                        onClicked: root.chosenName = modelData.name
                    }
                }
            }

            GridLayout {
                visible: root.spec !== null
                Layout.fillWidth: true
                columns: 2
                columnSpacing: 16
                rowSpacing: 10

                Caption { text: "Display" }
                Choices {
                    options: [{ key: "on", label: "On" }, { key: "off", label: "Off" }]
                    current: root.spec?.disabled ? "off" : "on"
                    blocked: root.enabledCount === 1 && !root.spec?.disabled ? ["off"] : []
                    onChosen: key => root.change({ disabled: key === "off", mirror: "" })
                }

                Caption { text: "Resolution" }
                Choices {
                    options: DisplayMath.resolutions(root.monitor?.modes ?? [], 8)
                    current: `${root.spec?.width}x${root.spec?.height}`
                    onChosen: key => {
                        const picked = options.find(option => option.key === key);
                        root.setResolution(picked.width, picked.height);
                    }
                }

                Caption { text: "Refresh rate" }
                Choices {
                    options: DisplayMath.rates(root.monitor?.modes ?? [], root.spec?.width ?? 0, root.spec?.height ?? 0)
                    current: (root.spec?.refresh ?? 0).toFixed(2)
                    onChosen: key => root.change({ refresh: Number(key) })
                }

                Caption { text: "Scale" }
                Choices {
                    options: DisplayMath.scales(root.spec?.width ?? 0, root.spec?.height ?? 0, root.spec?.scale ?? 1)
                    current: DisplayMath.scaleKey(root.spec?.scale ?? 1)
                    detail: `Looks like ${root.size.width} × ${root.size.height}`
                    onChosen: key => root.change({ scale: Number(key) })
                }

                Caption { text: "Rotation" }
                Choices {
                    options: DisplayMath.rotations
                    current: String(root.spec?.transform ?? 0)
                    onChosen: key => root.change({ transform: Number(key) })
                }

                Caption { text: "Mirror" }
                Choices {
                    options: [{ key: "", label: "Off" }].concat(root.mirrorTargets.map(target => ({ key: target.name, label: target.name })))
                    current: root.spec?.mirror ?? ""
                    detail: root.mirrorTargets.length === 0 ? "Needs a second display" : ""
                    onChosen: key => root.change({ mirror: key })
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
        property var blocked: []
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
                enabled: !choices.blocked.includes(modelData.key)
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
