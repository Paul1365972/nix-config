//@ pragma UseQApplication
//@ pragma Env QS_NO_RELOAD_POPUP=1
//@ pragma Env QS_ICON_THEME=Papirus-Dark

import QtQuick
import Quickshell
import qs.theme
import qs.services
import qs.bar
import qs.desktop
import qs.overlays
import qs.lock

ShellRoot {
    Variants {
        model: Quickshell.screens

        Scope {
            id: monitor
            required property ShellScreen modelData
            Desktop { screen: monitor.modelData }
            LazyLoader {
                active: !Theme.barIsLeftRail
                Bar { screen: monitor.modelData }
            }
            LazyLoader {
                active: Theme.barIsLeftRail
                SideRail { screen: monitor.modelData }
            }
        }
    }

    LazyLoader { active: Shell.active === "launcher"; Launcher {} }
    LazyLoader { active: Shell.active === "bento"; BentoHub {} }
    LazyLoader { active: Shell.active === "clipboard"; Clipboard {} }
    LazyLoader { active: Shell.active === "style"; StylePicker {} }
    LazyLoader { active: Shell.active === "session"; SessionMenu {} }
    LazyLoader { active: Shell.active === "shortcuts"; Shortcuts {} }

    NotificationPopups {}
    Osd {}
    PolkitDialog {}
    BatteryWarnings {}
    ThemeSync {}
    Lock {}
}
