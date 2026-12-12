import QtQuick

QtObject {
    property bool active: true
    property bool ready: false
    readonly property bool subscribed: ready && active

    signal adjust(int delta)

    Component.onCompleted: ready = true
    Component.onDestruction: ready = false
    onSubscribedChanged: adjust(subscribed ? 1 : -1)
}
