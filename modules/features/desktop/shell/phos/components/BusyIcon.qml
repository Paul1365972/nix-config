import QtQuick
import qs.theme

Icon {
    id: root

    property bool busy: false

    RotationAnimation on rotation {
        running: root.busy && root.visible && !Theme.reducedMotion
        from: 0
        to: 360
        duration: 1600
        loops: Animation.Infinite
        onRunningChanged: {
            if (!running)
                root.rotation = 0;
        }
    }
}
