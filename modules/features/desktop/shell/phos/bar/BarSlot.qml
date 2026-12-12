import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.theme
import qs.services
import "Modules.js" as Modules

Loader {
    id: slot

    required property string modelData
    required property ShellScreen screen
    required property var barWindow
    required property bool preview
    required property real elasticWidth
    property bool overflowed: false
    property bool registers: !preview
    property bool settled: false

    readonly property var module: Modules.find(modelData)
    readonly property bool wanted: item?.shown ?? false
    readonly property bool shown: wanted && !overflowed
    readonly property real targetWidth: shown ? item.displayWidth : 0
    property real footprint: targetWidth
    readonly property bool elastic: module.elastic === true && !(item?.idle ?? false)
    readonly property bool present: footprint > 0
    readonly property string settingsJson: JSON.stringify(Look.moduleSettings(modelData))
    readonly property var settings: JSON.parse(settingsJson)
    readonly property string face: settings.face
    readonly property var options: settings.options
    readonly property bool live: !preview && !Look.editing
    readonly property bool anchorsPanel: module.panel !== undefined && registers

    Layout.alignment: Qt.AlignVCenter
    Layout.preferredWidth: footprint
    width: footprint
    visible: present
    opacity: shown ? 1 : 0
    Component.onCompleted: {
        setSource(Qt.resolvedUrl(`modules/${module.component}.qml`), { slot: slot });
        settled = true;
        if (anchorsPanel)
            Bars.setAnchor(module.panel, screen, slot);
    }
    Component.onDestruction: {
        if (anchorsPanel)
            Bars.clearAnchor(module.panel, screen, slot);
    }

    Behavior on footprint {
        enabled: slot.settled
        NumberAnimation { duration: Theme.duration; easing.type: Easing.OutCubic }
    }

    Behavior on opacity {
        enabled: slot.settled
        NumberAnimation { duration: Theme.duration; easing.type: Easing.OutCubic }
    }

    MouseArea {
        anchors.fill: parent
        z: 1
        visible: slot.preview
        cursorShape: Qt.PointingHandCursor
        onClicked: Edit.selectModule(slot.modelData)
    }

    Rectangle {
        anchors { fill: parent; margins: -3 }
        z: 1
        visible: slot.preview && Edit.selectedModule === slot.modelData
        radius: (slot.item?.effectiveRadius ?? 0) + 3
        color: "transparent"
        border.width: 2
        border.color: Theme.accent
    }
}
