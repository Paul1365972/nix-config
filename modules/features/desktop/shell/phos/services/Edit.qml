pragma Singleton

import QtQuick
import Quickshell

Singleton {
    id: root

    property string selectedWidget: ""
    property var guides: []
    property bool dragging: false

    function clearGuides(): void {
        guides = [];
        dragging = false;
    }
}
