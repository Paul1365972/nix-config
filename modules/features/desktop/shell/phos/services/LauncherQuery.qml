pragma Singleton

import QtQuick
import Quickshell

Singleton {
    property string pending: ""

    function open(query: string): void {
        pending = query;
        Shell.open("launcher", Shell.focusedScreen);
    }
}
