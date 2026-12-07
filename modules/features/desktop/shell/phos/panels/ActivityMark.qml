import QtQuick
import qs.theme
import qs.services
import qs.components

Item {
    id: root

    required property var activity
    property color tint: Theme.accentInk
    property real size: 20

    readonly property real fraction: Activity.fraction(activity)
    readonly property bool ringed: fraction >= 0

    implicitWidth: size
    implicitHeight: size

    ProgressRing {
        visible: root.ringed
        anchors.fill: parent
        fraction: root.fraction
        tint: root.tint
        thickness: Math.max(2, root.size / 9)
        opacity: root.activity?.paused ? 0.55 : 1
    }

    BusyIcon {
        anchors.centerIn: parent
        name: root.activity?.icon ?? ""
        size: Math.round(root.size * (root.ringed ? 0.56 : 0.84))
        filled: true
        busy: root.activity?.busy === true
        color: root.tint
    }
}
