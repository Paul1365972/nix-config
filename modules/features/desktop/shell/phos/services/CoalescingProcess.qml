import QtQuick
import Quickshell.Io

Process {
    id: root

    property bool outdated: false

    signal settled(int exitCode)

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

    onExited: exitCode => {
        if (!outdated) {
            settled(exitCode);
            return;
        }
        outdated = false;
        running = true;
    }
}
