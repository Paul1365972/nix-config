pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.services
import qs.theme

Overlay {
    id: root

    required property string icon
    required property string placeholder
    required property var results
    readonly property alias query: field.text
    property string emptyText
    property bool allowRemoval: false
    property int rowHeight: 56
    property int leadingWidth: 34
    property int columns: 1
    property var legend: []
    property string legendKey: ""
    property Component preview: null

    readonly property bool tiled: columns > 1
    readonly property bool previewed: preview !== null
    readonly property int visibleRows: 7
    readonly property int listWidth: 400
    readonly property var current: results[view.currentIndex] ?? null

    signal selected(var result, bool alternate)
    signal removeRequested(var result)

    function fill(text: string): void {
        field.text = text;
        field.input.forceActiveFocus();
    }

    function choose(index: int, alternate: bool): void {
        const result = results[index];
        if (!result)
            return;
        selected(result, alternate);
        if (Shell.active === name)
            Shell.active = "";
    }

    function remove(index: int): void {
        removeRequested(results[index]);
        view.currentIndex = Math.min(index, results.length - 1);
    }

    Card {
        id: sheet
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height * 0.16
        width: Math.min(root.previewed ? 920 : 640, parent.width - 32)
        height: column.implicitHeight + 24

        Behavior on width { NumberAnimation { duration: Theme.duration; easing.type: Easing.OutCubic } }

        property real reveal: 0
        opacity: reveal
        scale: 0.96 + 0.04 * reveal
        Component.onCompleted: revealAnim.start()

        NumberAnimation {
            id: revealAnim
            target: sheet
            property: "reveal"
            from: 0
            to: 1
            duration: Theme.look.motion === "snap" ? 120 : 190
            easing.type: Easing.OutCubic
        }

        MouseArea { anchors.fill: parent }

        ColumnLayout {
            id: column
            anchors.fill: parent
            anchors.margins: 12
            spacing: 10

            Field {
                id: field
                Layout.fillWidth: true
                implicitHeight: 50
                icon: root.icon
                placeholder: root.placeholder
                onTextChanged: view.currentIndex = 0
                onAccepted: root.choose(view.currentIndex, false)
                input.Keys.onPressed: event => {
                    const control = event.modifiers & Qt.ControlModifier;
                    const shift = event.modifiers & Qt.ShiftModifier;
                    if (event.key === Qt.Key_Down || (event.key === Qt.Key_J && control))
                        view.moveCurrentIndexDown();
                    else if (event.key === Qt.Key_Up || (event.key === Qt.Key_K && control))
                        view.moveCurrentIndexUp();
                    else if (event.key === Qt.Key_Tab || (event.key === Qt.Key_Right && root.tiled))
                        view.moveCurrentIndexRight();
                    else if (event.key === Qt.Key_Backtab || (event.key === Qt.Key_Left && root.tiled))
                        view.moveCurrentIndexLeft();
                    else if (event.key === Qt.Key_Return && shift)
                        root.choose(view.currentIndex, true);
                    else if (root.allowRemoval && event.key === Qt.Key_Delete && shift && root.current)
                        root.remove(view.currentIndex);
                    else
                        return;
                    event.accepted = true;
                }
            }

            Txt {
                Layout.leftMargin: 12
                visible: view.count === 0 && root.emptyText !== ""
                text: root.emptyText
                color: Theme.textMuted
            }

            RowLayout {
                Layout.fillWidth: true
                visible: view.count > 0
                spacing: 12

                GridView {
                    id: view
                    Layout.fillWidth: !root.previewed
                    Layout.preferredWidth: root.previewed ? root.listWidth : -1
                    Layout.preferredHeight: root.previewed ? root.visibleRows * root.rowHeight : Math.min(contentHeight, root.tiled ? 5 * cellHeight : root.visibleRows * root.rowHeight)
                    Layout.alignment: Qt.AlignTop
                    clip: true
                    cellWidth: Math.floor(width / root.columns)
                    cellHeight: root.tiled ? cellWidth : root.rowHeight
                    model: root.results
                    highlightMoveDuration: Theme.durationFast
                    boundsBehavior: Flickable.StopAtBounds
                    highlight: Box {
                        width: view.cellWidth
                        height: view.cellHeight
                        radius: Theme.radius
                        color: Theme.surfaceHigh
                    }
                    delegate: root.tiled ? tile : row
                }

                Loader {
                    id: previewer
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    visible: root.previewed
                    active: root.previewed
                    sourceComponent: root.preview

                    Binding {
                        target: previewer.item
                        property: "entry"
                        value: root.current
                        when: previewer.item !== null
                    }
                }
            }

            RowLayout {
                visible: root.tiled && root.current !== null
                Layout.fillWidth: true
                Layout.leftMargin: 12
                Layout.rightMargin: 12
                spacing: 10

                Txt {
                    text: root.current?.title ?? ""
                    font.weight: Font.Medium
                }

                Txt {
                    Layout.fillWidth: true
                    text: root.current?.detail ?? ""
                    color: Theme.textFaint
                    font.pixelSize: Theme.fontSmall
                }
            }

            SearchLegend {
                visible: root.legend.length > 0
                Layout.fillWidth: true
                Layout.leftMargin: 6
                entries: root.legend
                currentKey: root.legendKey
                onPicked: entry => root.fill(entry.prefix)
            }
        }
    }

    Component {
        id: row

        SearchRow {
            width: view.cellWidth
            height: view.cellHeight
            leadingWidth: root.leadingWidth
            current: GridView.isCurrentItem
            onPositionChanged: view.currentIndex = index
            onClicked: root.choose(index, false)
        }
    }

    Component {
        id: tile

        SearchTile {
            width: view.cellWidth
            height: view.cellHeight
            current: GridView.isCurrentItem
            onPositionChanged: view.currentIndex = index
            onClicked: root.choose(index, false)
        }
    }
}
