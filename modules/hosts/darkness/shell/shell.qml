//@ pragma Env QS_NO_RELOAD_POPUP=1

import Quickshell
import Quickshell.Io

ShellRoot {
    Home {}
    Bar {}
    VolumeOverlay {}

    IpcHandler {
        target: "home"

        function toggle(): void {
            Desk.toggleHome();
        }
    }
}
