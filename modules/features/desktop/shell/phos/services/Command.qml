import QtQuick
import Quickshell.Io

Process {
    id: root

    property var done: null

    running: true
    stdout: StdioCollector { id: output }
    stderr: StdioCollector { id: complaint }
    onExited: exitCode => {
        if (done)
            done(exitCode, output.text.trim(), complaint.text.trim());
        destroy();
    }
}
