import QtQuick

Rectangle {
    implicitHeight: 10
    radius: height / 2
    color: Theme.raised

    Rectangle {
        width: Sound.volume * parent.width
        height: parent.height
        radius: parent.radius
        color: Sound.muted ? Theme.muted : Theme.gold
    }
}
