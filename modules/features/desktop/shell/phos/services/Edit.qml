pragma Singleton

import QtQuick
import Quickshell

Singleton {
    id: root

    property string selectedWidget: ""
    property string selectedModule: ""
    property var guides: []
    property var overflow: []
    property bool dragging: false

    function selectWidget(id: string): void {
        selectedWidget = id;
        Shell.editTab = "widgets";
    }

    function selectModule(id: string): void {
        selectedModule = id;
        Shell.editTab = "bar";
    }

    function clearSelection(): void {
        selectedWidget = "";
        selectedModule = "";
    }

    function clearGuides(): void {
        guides = [];
        dragging = false;
    }

    onSelectedWidgetChanged: {
        if (selectedWidget !== "")
            selectedModule = "";
    }
    onSelectedModuleChanged: {
        if (selectedModule !== "")
            selectedWidget = "";
    }
}
