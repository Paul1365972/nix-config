import QtQuick
import qs.theme
import qs.components

Column {
    id: root

    property date now: new Date()
    property bool overImage: false

    readonly property string styleKey: Theme.look.key
    readonly property bool isSekai: styleKey === "sekaipop"
    readonly property bool isBruteon: styleKey === "bruteon"
    readonly property bool isHigan: styleKey === "higan"
    readonly property bool isTsuki: styleKey === "tsuki"
    readonly property bool isComic: isSekai || isBruteon
    readonly property color ink: overImage ? "#ffffff" : Theme.text
    readonly property string dateText: isTsuki
        ? `[ PHOS · ${Qt.formatDateTime(now, "yyyy.MM.dd")} ]`
        : now.toLocaleDateString(Qt.locale(), "dddd, d. MMMM")

    spacing: isComic ? 6 : 12

    OutlineText {
        anchors.horizontalCenter: parent.horizontalCenter
        text: Qt.formatDateTime(root.now, "HH:mm")
        font.family: Theme.displayFamily
        font.pixelSize: Math.round(Theme.fontDisplay * 1.45)
        font.weight: root.isSekai ? Font.Black : root.isBruteon ? Font.ExtraBold : root.isHigan || root.isTsuki ? Font.Normal : Font.Bold
        font.letterSpacing: root.isSekai ? 3 : root.isTsuki ? 2 : 0
        fillColor: root.isSekai ? "#ffffff" : root.isBruteon ? Theme.surface : root.ink
        strokeColor: root.isSekai ? Theme.barSurface : Theme.frame
        strokeWidth: root.isSekai ? 5 : root.isBruteon ? 4 : 0
    }

    Item {
        anchors.horizontalCenter: parent.horizontalCenter
        width: pill.width
        height: pill.height + (root.isComic ? Theme.hardShadow : 0)

        Rectangle {
            visible: root.isComic && Theme.hardShadow > 0
            y: Theme.hardShadow
            width: pill.width
            height: pill.height
            radius: pill.radius
            color: root.isSekai ? Theme.barSurface : Theme.shadowColor
        }

        Rectangle {
            id: pill
            width: dateLabel.implicitWidth + (root.isTsuki ? 22 : 32)
            height: root.isTsuki ? 28 : 36
            radius: root.isTsuki ? 0 : height / 2
            color: root.isSekai ? Theme.accent
                : root.isBruteon ? Theme.bannerTint
                : root.isTsuki ? "transparent"
                : root.overImage ? Qt.alpha("#000000", 0.34) : Theme.surfaceHigh
            border.width: root.isComic ? Math.max(2, Theme.borderWidth) : 1
            border.color: root.isSekai ? Theme.barSurface
                : root.isBruteon ? Theme.frame
                : Qt.alpha(root.ink, root.isTsuki ? 0.6 : 0.22)

            Txt {
                id: dateLabel
                anchors.centerIn: parent
                text: root.isComic ? root.dateText.toUpperCase() : root.dateText
                color: root.isSekai ? Theme.accentText : root.isBruteon ? Theme.frame : root.ink
                font.family: root.isHigan ? Theme.displayFamily : Theme.fontFamily
                font.italic: root.isHigan
                font.pixelSize: root.isTsuki ? Theme.fontBody : Theme.fontTitle
                font.weight: root.isComic ? Font.ExtraBold : root.isHigan ? Font.Normal : Font.Medium
                font.letterSpacing: root.isComic ? 1.2 : root.isTsuki ? 1.6 : 0
            }
        }
    }
}
