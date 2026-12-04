import QtQuick

QtObject {
    property string key
    property string name
    property string tagline
    property bool dark: true

    property color background
    property color surface
    property color surfaceHigh
    property color outline
    property color text
    property color textMuted
    property color textFaint
    property color accent
    property color onAccent
    property color secondary
    property color success
    property color warning
    property color error

    property list<color> glows
    property list<color> terminal
}
