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
            Greetd.launch(["uwsm", "start", "hyprland-uwsm.desktop"]);
        }
    }

    FloatingWindow {
        LockScreen {
            anchors.fill: parent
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
