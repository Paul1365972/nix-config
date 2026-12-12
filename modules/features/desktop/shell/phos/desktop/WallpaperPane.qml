import QtQuick
import QtQuick.Window
import qs.theme
import qs.services

Item {
    id: root

    required property string path
    required property string motion
    required property color beam
    required property bool preview
    readonly property bool wipe: motion === "scan" || motion === "dots"
    property bool playing: true

    readonly property bool moving: Wallpapers.animated(path)
    readonly property string source: path === "" ? "" : `file://${path}`
    readonly property bool ready: path === "" || (moving ? movingImage.status === AnimatedImage.Ready : stillImage.status === Image.Ready)
    readonly property bool failed: moving ? movingImage.status === AnimatedImage.Error : stillImage.status === Image.Error
    readonly property bool settled: ready && progress === 1
    property real progress: motion === "cut" ? 1 : 0

    visible: ready
    opacity: motion === "fade" ? progress : 1

    NumberAnimation on progress {
        running: root.ready && root.motion !== "cut"
        to: 1
        duration: Theme.reducedMotion ? 0 : root.preview ? 220 : root.wipe ? 460 : 300
        easing.type: root.wipe ? Easing.InOutQuad : Easing.OutCubic
    }

    Item {
        anchors.fill: parent
        layer.enabled: root.wipe && root.progress < 1
        layer.smooth: true
        layer.effect: ShaderEffect {
            property var source
            property real progress: root.progress
            property real viewWidth: root.width
            property real viewHeight: root.height
            property real dots: root.motion === "dots" ? 1 : 0
            property color beam: root.beam
            fragmentShader: Qt.resolvedUrl("../shaders/scan.frag.qsb")
        }

        Image {
            id: stillImage
            anchors.fill: parent
            visible: !root.moving
            source: root.moving ? "" : root.source
            cache: false
            sourceSize.width: width * Screen.devicePixelRatio
            sourceSize.height: height * Screen.devicePixelRatio
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
        }

        AnimatedImage {
            id: movingImage
            anchors.fill: parent
            visible: root.moving
            source: root.moving ? root.source : ""
            cache: false
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            playing: root.visible && root.playing && !Theme.reducedMotion
        }
    }
}
