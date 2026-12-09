import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.theme
import "../services/Paths.js" as Paths

Item {
    id: root

    property string icon
    property string application
    property string fallback: "apps"
    property color fallbackColor: Theme.textMuted
    property real size: 16

    readonly property string themeUrlPrefix: "image://icon/"
    readonly property string requested: icon || (application !== "" ? DesktopEntries.heuristicLookup(application)?.icon ?? "" : "") || application
    readonly property bool bundledWithApp: requested.startsWith(themeUrlPrefix) && requested.includes("?path=")
    readonly property string themedName: requested.startsWith(themeUrlPrefix) && !bundledWithApp ? decodeURIComponent(requested.slice(themeUrlPrefix.length)) : requested
    readonly property string source: themedName === "" ? ""
        : themedName.startsWith("/") ? Paths.toUrl(themedName)
        : /^[a-z][a-z0-9+.-]*:/i.test(themedName) ? themedName
        : Quickshell.iconPath(themedName, true)
    readonly property bool missing: image.status === Image.Null || image.status === Image.Error

    implicitWidth: size
    implicitHeight: size

    IconImage {
        id: image
        anchors.fill: parent
        source: root.source
        asynchronous: true
        visible: status === Image.Ready
    }

    Icon {
        anchors.centerIn: parent
        visible: root.missing
        name: root.fallback
        size: Math.round(root.size * 0.9)
        color: root.fallbackColor
    }
}
