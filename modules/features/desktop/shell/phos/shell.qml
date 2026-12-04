//@ pragma UseQApplication
//@ pragma Env QS_NO_RELOAD_POPUP=1

import QtQuick
import Quickshell
import qs.services
import qs.bar
import qs.desktop
import qs.overlays
import qs.lock

ShellRoot {
    Variants {
        model: Quickshell.screens

        Desktop {}
    }

    Variants {
        model: Quickshell.screens

        Bar {}
    }

    Variants {
        model: Quickshell.screens

        ScreenCorners {}
    }

    NotificationPopups {}
    Osd {}
    Launcher {}
    StylePicker {}
    SessionMenu {}
    Clipboard {}
    PolkitDialog {}
    Lock {}

    Component.onCompleted: [ThemeSync.signature, NightLight.active, Brightness.available, Media.active]
}
