pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import "ShareRequest.js" as ShareRequest

Singleton {
    id: root

    readonly property string runtimeDirectory: Quickshell.env("XDG_RUNTIME_DIR") || "/tmp"
    readonly property bool asking: requester !== null

    property Socket requester: null
    property var outputs: []
    property var windows: []
    property bool rememberByDefault: false

    function receive(connection: Socket, line: string): void {
        if (requester !== null) {
            reply(connection, "");
            return;
        }
        let request;
        try {
            request = JSON.parse(line);
        } catch (error) {
            console.warn(`Share picker request is not JSON: ${error}`);
            reply(connection, "");
            return;
        }
        outputs = ShareRequest.outputsOf(request.outputs ?? "");
        windows = ShareRequest.windowsOf(request.windows ?? "");
        rememberByDefault = request.remember === true;
        requester = connection;
    }

    function reply(connection: Socket, text: string): void {
        connection.write(`${text}\n`);
        connection.flush();
        connection.connected = false;
    }

    function share(choice: string, remember: bool): void {
        const connection = requester;
        requester = null;
        if (connection !== null)
            reply(connection, ShareRequest.answer(choice, remember));
    }

    function cancel(): void {
        const connection = requester;
        requester = null;
        if (connection !== null)
            reply(connection, "");
    }

    function drop(connection: Socket): void {
        if (requester === connection)
            requester = null;
    }

    SocketServer {
        active: !Settings.isGreeter
        path: `${root.runtimeDirectory}/phos-share-picker.sock`
        handler: Component {
            Socket {
                id: connection

                parser: SplitParser {
                    onRead: line => root.receive(connection, line)
                }
                onConnectionStateChanged: {
                    if (!connected)
                        root.drop(connection);
                }
            }
        }
    }
}
