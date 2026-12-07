import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    id: root

    property string sent: ""

    readonly property string params: Equalizer.params

    function push(): void {
        if (params === "" || setter.running)
            return;
        sent = params;
        setter.exec(["pw-cli", "set-param", String(Equalizer.node.id), "Props", params]);
    }

    onParamsChanged: push()

    Process {
        running: Equalizer.enabled
        command: ["pipewire", "-c", Quickshell.shellPath("services/equalizer.conf")]
    }

    Process {
        id: setter
        onExited: {
            if (root.params !== root.sent)
                root.push();
        }
    }
}
