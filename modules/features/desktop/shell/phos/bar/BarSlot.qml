import QtQuick
import QtQuick.Layouts
import Quickshell
import "Modules.js" as Modules

Loader {
    id: slot

    required property string modelData
    required property ShellScreen screen
    required property var barWindow
    required property var registerAnchor
    required property bool preview
    required property real elasticWidth

    readonly property var module: Modules.find(modelData)
    readonly property bool shown: item?.shown ?? false

    Layout.alignment: Qt.AlignVCenter
    visible: shown
    Component.onCompleted: setSource(Qt.resolvedUrl(`modules/${module.component}.qml`), { slot: slot })
    onLoaded: {
        if (module.panel && registerAnchor)
            registerAnchor(module.panel, item);
    }
}
