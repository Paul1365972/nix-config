import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.theme
import qs.services
import qs.components
import "../services/Paths.js" as Paths

Item {
    id: root

    required property var modelData
    required property ShelfContent content

    readonly property string path: modelData.path
    readonly property bool picked: content.selected.includes(path)
    readonly property var carried: picked ? content.chosen : [path]
    readonly property real pixelRatio: QsWindow.window?.devicePixelRatio ?? 1
    readonly property var kind: Paths.kind(path, modelData.folder)
    readonly property bool pictured: Paths.isPicture(path)

    Drag.dragType: Drag.Automatic
    Drag.supportedActions: Qt.CopyAction
    Drag.mimeData: ({ "text/uri-list": Shelf.uriList(carried) })
    Drag.active: pointer.drag.active
    Drag.hotSpot: Qt.point(24, 24)
    Drag.imageSourceSize: pictured ? Qt.size(128, 128) : Qt.size(48, 48)
    Drag.imageSource: !pointer.pressed ? "" : pictured ? Paths.toUrl(path) : Quickshell.iconPath(kind.themed, Paths.plainKind.themed)

    Item {
        id: carrier
    }

    MouseArea {
        id: pointer
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        drag.target: carrier
        onClicked: root.content.toggle(root.path)
        onDoubleClicked: Shelf.view(root.path)
    }

    ClippingRectangle {
        id: thumb
        width: parent.width
        height: 62
        radius: Theme.radiusSmall
        color: Theme.surfaceHigh
        border.width: root.picked ? 2 : (Theme.borderWidth > 1 ? Theme.borderWidth : 0)
        border.color: root.picked ? Theme.accentInk : Theme.frame

        Icon {
            anchors.centerIn: parent
            visible: preview.status !== Image.Ready
            name: root.kind.icon
            size: 28
            color: Theme.textMuted
        }

        Image {
            id: preview
            anchors.fill: parent
            source: root.pictured ? Paths.toUrl(root.path) : ""
            sourceSize: Qt.size(Math.round(width * root.pixelRatio), Math.round(height * root.pixelRatio))
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            autoTransform: true
        }
    }

    Txt {
        anchors { left: parent.left; right: parent.right; top: thumb.bottom; topMargin: 4 }
        horizontalAlignment: Text.AlignHCenter
        elide: Text.ElideMiddle
        text: Paths.name(root.path)
        color: root.picked ? Theme.accentInk : Theme.text
        font.pixelSize: Theme.fontSmall - 1
        font.weight: Font.DemiBold
    }

    IconButton {
        visible: pointer.containsMouse || containsMouse
        anchors { right: parent.right; top: parent.top; margins: 3 }
        implicitWidth: 20
        implicitHeight: 20
        restColor: Theme.barSurface
        icon: "close"
        iconSize: 13
        iconColor: Theme.barText
        onClicked: Shelf.remove(root.path)
    }
}
