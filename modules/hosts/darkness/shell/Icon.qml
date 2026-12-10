import QtQuick

Text {
    property int size: 28

    color: Theme.cream
    font.family: Theme.iconFamily
    font.pixelSize: size
    font.variableAxes: ({ FILL: 1, wght: 500 })
}
