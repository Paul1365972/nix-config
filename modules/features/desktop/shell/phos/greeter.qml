pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.Greetd
import qs.lock

ShellRoot {
    id: root

    property string password: ""
    property bool failed: false

    Connections {
        target: Greetd

        function onAuthMessage(message: string, error: bool, responseRequired: bool, echoResponse: bool): void {
            if (responseRequired)
                Greetd.respond(root.password);
        }

        function onAuthFailure(message: string): void {
            root.password = "";
            root.failed = true;
        }

        function onReadyToLaunch(): void {
            Greetd.launch(["systemd-cat", "--identifier=uwsm", "uwsm", "start", "hyprland-uwsm.desktop"]);
        }
    }

    FloatingWindow {
        id: window

        readonly property real nativeLeft: Math.min(...Quickshell.screens.map(screen => screen.x))
        readonly property real nativeTop: Math.min(...Quickshell.screens.map(screen => screen.y))

        color: "black"

        Repeater {
            model: Quickshell.screens

            LockScreen {
                required property ShellScreen modelData

                x: (modelData.x - window.nativeLeft) / modelData.devicePixelRatio
                y: (modelData.y - window.nativeTop) / modelData.devicePixelRatio
                width: modelData.width
                height: modelData.height
                password: root.password
                busy: Greetd.state !== GreetdState.Inactive
                failed: root.failed
                onPasswordEdited: text => root.password = text
                onSubmitted: {
                    root.failed = false;
                    Greetd.createSession(Quickshell.env("GREETER_USER"));
                }
            }
        }
    }
}
