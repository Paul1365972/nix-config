//@ pragma UseQApplication
//@ pragma Env QS_NO_RELOAD_POPUP=1
//@ pragma Env QS_ICON_THEME=Papirus-Dark

import QtQuick
import Quickshell
import qs.theme
import qs.services
import qs.bar
import qs.desktop
import qs.lock
// Quickshell resolves sibling types only in folders that a module import names.
import qs.panels
import qs.overlays
import qs.edit
import "panels/Panels.js" as Panels
import "overlays/Overlays.js" as Overlays

ShellRoot {
    Variants {
        model: Quickshell.screens

        Scope {
            id: monitor
            required property ShellScreen modelData
            Desktop { screen: monitor.modelData }
            Bar { screen: monitor.modelData }
        }
    }

    Variants {
        model: Panels.list

        Scope {
            id: panel

            required property var modelData
            readonly property bool shown: Shell.active === modelData.name

            onShownChanged: {
                if (shown)
                    loader.active = true;
            }

            LazyLoader {
                id: loader
                source: Qt.resolvedUrl(`panels/${panel.modelData.component}.qml`)
            }

            Connections {
                target: loader.item

                function onPresentChanged(): void {
                    if (!loader.item.present)
                        loader.active = false;
                }
            }
        }
    }

    Variants {
        model: Overlays.list

        LazyLoader {
            required property var modelData
            active: modelData.always === true || Shell.active === modelData.name
            source: Qt.resolvedUrl(`${modelData.folder ?? "overlays"}/${modelData.component}.qml`)
        }
    }

    BatteryWarnings {}
    LookCommands {}
    LauncherCommands {}
    LaptopCommands {}
    EqualizerEngine {}
    ThemeSync {}
    Lock {}
}
