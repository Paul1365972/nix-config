import QtQuick
import ".."

BarModule {
    id: root

    clickable: false
    implicitWidth: workspaces.implicitWidth + (pillFrame ? 16 : 6)

    Workspaces {
        id: workspaces
        anchors.centerIn: parent
        screen: root.screen
        interactive: root.interactive
        face: root.face
        minimum: root.options.minimum
        iconLimit: root.options.icons
    }
}
