import QtQuick
import QtQuick.Controls as Controls
import qs.theme

Flickable {
    id: view

    required property Component page
    required property int limit
    property int direction: 1

    function revealFocus(): void {
        const item = view.Window.window?.activeFocusItem;
        if (!item || !body.activeFocus || item === body)
            return;
        const y = item.mapToItem(body, 0, 0).y;
        const top = y - 14;
        const bottom = y + item.height + 14;
        if (top < contentY)
            contentY = Math.max(0, top);
        else if (bottom > contentY + height)
            contentY = Math.max(0, Math.min(contentHeight - height, bottom - height));
    }

    onContentHeightChanged: Qt.callLater(revealFocus)
    implicitHeight: Math.max(0, Math.min(limit, contentHeight))
    contentHeight: body.implicitHeight
    interactive: contentHeight > height + 1
    boundsBehavior: Flickable.StopAtBounds
    clip: true
    focus: true
    Controls.ScrollBar.vertical: Controls.ScrollBar {}

    Connections {
        target: view.Window.window
        function onActiveFocusItemChanged(): void { view.revealFocus(); }
    }

    Loader {
        id: body
        width: view.width
        focus: true
        sourceComponent: view.page
        onLoaded: {
            view.contentY = 0;
            entrance.restart();
        }

        ParallelAnimation {
            id: entrance
            NumberAnimation {
                target: body
                property: "x"
                from: view.direction * (Theme.precise ? 8 : 26)
                to: 0
                duration: Theme.duration
                easing.type: Theme.enterCurve
                easing.overshoot: 0.6
            }
            NumberAnimation { target: body; property: "opacity"; from: 0; to: 1; duration: Theme.durationFast }
        }
    }
}
