pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.theme
import qs.services
import qs.components

PanelWindow {
    id: root

    property int current: -1

    readonly property bool isSekai: Theme.rice.key === "sekaipop"
    readonly property int menuWidth: 236
    readonly property int shadowMargin: Theme.hardShadow + 4
    readonly property var entries: [
        { action: "edit", label: "Edit Desktop", icon: "dashboard_customize" },
        { action: "wallpapers", label: "Wallpapers", icon: "wallpaper" },
        isSekai
            ? { action: "groups", label: "Group Themes", icon: "palette" }
            : { action: "style", label: "Switch Rice", icon: "style" },
        { action: "bento", label: "Bento Hub", icon: "dashboard" }
    ]

    function run(action: string): void {
        const target = root.screen;
        if (action === "edit")
            Shell.openEdit(target, "widgets");
        else if (action === "groups")
            Shell.openEdit(target, "theme");
        else
            Shell.toggle(action, target);
    }

    function step(delta: int): void {
        const count = entries.length;
        current = current < 0 ? (delta > 0 ? 0 : count - 1) : (current + delta + count) % count;
    }

    screen: Shell.menuScreen ?? Shell.focusedScreen
    visible: Shell.menuOpen
    anchors { top: true; left: true }
    margins.left: Math.round(Math.max(8, Math.min((screen?.width ?? 1600) - implicitWidth - 8, Shell.menuX)))
    margins.top: Math.round(Math.max(8, Math.min((screen?.height ?? 900) - implicitHeight - 8, Shell.menuY)))
    implicitWidth: menuWidth + shadowMargin
    implicitHeight: card.height + shadowMargin
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "phos-menu"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

    onVisibleChanged: {
        if (!visible)
            return;
        current = -1;
        revealAnimation.restart();
        column.forceActiveFocus();
    }

    HyprlandFocusGrab {
        active: root.visible
        windows: [root]
        onCleared: Shell.closeMenu()
    }

    Card {
        id: card

        property real reveal: 1

        width: root.menuWidth
        height: column.implicitHeight + 12
        opacity: reveal
        scale: 0.92 + 0.08 * reveal
        transformOrigin: Item.TopLeft

        NumberAnimation {
            id: revealAnimation
            target: card
            property: "reveal"
            from: 0
            to: 1
            duration: Theme.rice.motion === "snap" ? 100 : 170
            easing.type: Easing.OutCubic
        }

        Column {
            id: column
            x: 6
            y: 6
            width: parent.width - 12
            spacing: 2
            focus: true

            Keys.onEscapePressed: Shell.closeMenu()
            Keys.onPressed: event => {
                if (event.key === Qt.Key_Down || event.key === Qt.Key_Tab || event.key === Qt.Key_J)
                    root.step(1);
                else if (event.key === Qt.Key_Up || event.key === Qt.Key_Backtab || event.key === Qt.Key_K)
                    root.step(-1);
                else if ((event.key === Qt.Key_Return || event.key === Qt.Key_Enter) && root.current >= 0)
                    root.run(root.entries[root.current].action);
                else
                    return;
                event.accepted = true;
            }

            Txt {
                x: 10
                width: parent.width - 20
                height: 24
                text: `PHOS · ${Theme.rice.name.toUpperCase()}`
                color: Theme.textFaint
                font.pixelSize: 10
                font.weight: Font.ExtraBold
                font.letterSpacing: 1.2
            }

            Repeater {
                model: root.entries

                Clickable {
                    id: entry

                    required property var modelData
                    required property int index
                    readonly property bool selected: root.current === index
                    readonly property color ink: selected ? Theme.accentText : Theme.text

                    width: column.width
                    height: 36
                    radius: Theme.radiusSmall
                    highlighted: selected
                    onEntered: root.current = index
                    onClicked: root.run(modelData.action)

                    Icon {
                        x: 10
                        anchors.verticalCenter: parent.verticalCenter
                        name: entry.modelData.icon
                        size: 18
                        filled: entry.selected
                        color: entry.selected ? Theme.accentText : Theme.accentInk
                    }

                    Txt {
                        x: 38
                        width: parent.width - 48
                        anchors.verticalCenter: parent.verticalCenter
                        text: entry.modelData.label
                        color: entry.ink
                        font.weight: Font.DemiBold
                    }
                }
            }
        }
    }
}
