import QtQuick
import qs.services

Icon {
    id: root

    property bool busy: false

    RotationAnimation on rotation {
        running: root.busy && !Shell.powerSaving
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
