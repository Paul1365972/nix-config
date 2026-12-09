import QtQuick
import Quickshell.Io

Process {
    id: root

    property bool outdated: false

    function request(): void {
        if (running)
            outdated = true;
        else
            running = true;
    }

    function stop(): void {
        outdated = false;
        running = false;
    }

    onExited: {
        if (!outdated)
            return;
        outdated = false;
        running = true;
    }
}
