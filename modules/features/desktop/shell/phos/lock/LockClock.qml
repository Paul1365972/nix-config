import QtQuick
import qs.theme
import qs.components

Column {
    id: root

    property date now: new Date()
    property bool overImage: false

    readonly property bool outlined: Theme.look.clock === "outline"
    readonly property bool serif: Theme.look.clock === "serif"
    readonly property bool digital: Theme.look.clock === "digital"
    readonly property color ink: overImage ? "#ffffff" : Theme.text
    readonly property string dateText: digital
        ? `[ PHOS · ${Qt.formatDateTime(now, "yyyy.MM.dd")} ]`
        : now.toLocaleDateString(Qt.locale(), "dddd, d. MMMM")

    spacing: outlined ? 6 : 12

    OutlineText {
        anchors.horizontalCenter: parent.horizontalCenter
        text: Qt.formatDateTime(root.now, "HH:mm")
        font.family: Theme.displayFamily
        font.pixelSize: Math.round(Theme.fontDisplay * 1.45)
        font.weight: root.outlined ? Font.Black : root.serif || root.digital ? Font.Normal : Font.Bold
        font.letterSpacing: root.outlined ? 3 : root.digital ? 2 : 0
        fillColor: root.outlined ? "#ffffff" : root.ink
        strokeColor: root.outlined ? Theme.barSurface : Theme.frame
        strokeWidth: root.outlined ? 5 : 0
    }

    Item {
        anchors.horizontalCenter: parent.horizontalCenter
        width: pill.width
        height: pill.height + (root.outlined ? Theme.hardShadow : 0)

        Rectangle {
            visible: root.outlined && Theme.hardShadow > 0
            y: Theme.hardShadow
            width: pill.width
            height: pill.height
            radius: pill.radius
            color: root.outlined ? Theme.barSurface : Theme.shadowColor
        }

        Rectangle {
            id: pill
            width: dateLabel.implicitWidth + (root.digital ? 22 : 32)
            height: root.digital ? 28 : 36
            radius: root.digital ? 0 : height / 2
            color: root.outlined ? Theme.accent
                : root.digital ? "transparent"
                : root.overImage ? Qt.alpha("#000000", 0.34) : Theme.surfaceHigh
            border.width: root.outlined ? Math.max(2, Theme.borderWidth) : 1
            border.color: root.outlined ? Theme.barSurface
                : Qt.alpha(root.ink, root.digital ? 0.6 : 0.22)

            Txt {
                id: dateLabel
                anchors.centerIn: parent
                text: root.outlined ? root.dateText.toUpperCase() : root.dateText
                color: root.outlined ? Theme.accentText : root.ink
                font.family: root.serif ? Theme.displayFamily : Theme.fontFamily
                font.italic: root.serif
                font.pixelSize: root.digital ? Theme.fontBody : Theme.fontTitle
                font.weight: root.outlined ? Font.ExtraBold : root.serif ? Font.Normal : Font.Medium
                font.letterSpacing: root.outlined ? 1.2 : root.digital ? 1.6 : 0
            }
        }
    }
}
