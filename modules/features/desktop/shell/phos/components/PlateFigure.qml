import QtQuick

OutlineText {
    required property Plate plate

    font.pixelSize: 46
    strokeWidth: plate.crisp ? 2.5 : 1
    fillColor: plate.bright ? plate.paper : plate.ink
    strokeColor: plate.bright ? plate.ink : plate.paper
}
