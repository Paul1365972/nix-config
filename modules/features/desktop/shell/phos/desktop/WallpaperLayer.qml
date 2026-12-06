import QtQuick
import Quickshell
import qs.theme
import qs.services

Item {
    id: root

    required property ShellScreen screen
    property bool animated: true

    readonly property bool hasImage: Wallpapers.usingImage
    readonly property string activeMode: {
        if (Settings.wallpaperTransition === "contagion" || Settings.wallpaperTransition === "scan")
            return Settings.wallpaperTransition;
        return Theme.rice.transitionDefault ?? "scan";
    }

    property url displayedSource: Wallpapers.source
    property url outgoingSource: ""
    property bool transitioning: false
    property real transitionProgress: 1
    property real transitionSeed: 1
    property color transitionAccent: Theme.accent
    property real transitionMode: 0

    function maybeStartTransition(): void {
        if (transitioning && !transitionAnim.running && previousImage.status === Image.Ready && currentImage.status === Image.Ready)
            transitionAnim.restart();
    }

    function beginTransition(nextSource: url): void {
        if (nextSource === displayedSource)
            return;
        if (displayedSource.toString() === "" || nextSource.toString() === "" || Shell.powerSaving) {
            transitionAnim.stop();
            transitioning = false;
            outgoingSource = "";
            displayedSource = nextSource;
            return;
        }
        outgoingSource = displayedSource;
        displayedSource = nextSource;
        transitionAccent = Theme.accent;
        transitionMode = activeMode === "scan" ? 1.0 : 0.0;
        transitionSeed = Math.random() * 97 + 1;
        transitionProgress = 0;
        transitioning = true;
        maybeStartTransition();
    }

    Connections {
        target: Wallpapers
        function onSourceChanged(): void { root.beginTransition(Wallpapers.source); }
    }

    NumberAnimation {
        id: transitionAnim
        target: root
        property: "transitionProgress"
        from: 0
        to: 1
        duration: root.transitionMode > 0.5 ? 650 : 1200
        easing.type: root.transitionMode > 0.5 ? Easing.InOutCubic : Easing.Linear
        onFinished: {
            root.transitioning = false;
            root.outgoingSource = "";
        }
    }

    Image {
        id: previousImage
        anchors.fill: parent
        visible: root.transitioning
        source: root.outgoingSource
        sourceSize.width: root.screen.width * root.screen.devicePixelRatio
        sourceSize.height: root.screen.height * root.screen.devicePixelRatio
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        onStatusChanged: root.maybeStartTransition()
    }

    Image {
        id: currentImage
        anchors.fill: parent
        visible: root.hasImage && !Wallpapers.animatedImage
        source: Wallpapers.animatedImage ? "" : root.displayedSource
        sourceSize.width: root.screen.width * root.screen.devicePixelRatio
        sourceSize.height: root.screen.height * root.screen.devicePixelRatio
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        onStatusChanged: root.maybeStartTransition()
    }

    AnimatedImage {
        id: animatedPicture
        anchors.fill: parent
        visible: root.hasImage && Wallpapers.animatedImage
        source: Wallpapers.animatedImage ? root.displayedSource : ""
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        playing: visible && root.animated && !Shell.powerSaving
    }

    ShaderEffectSource {
        id: previousSnapshot
        sourceItem: previousImage
        live: root.transitioning
        hideSource: root.transitioning && previousImage.status === Image.Ready && currentImage.status === Image.Ready
    }

    ShaderEffectSource {
        id: currentSnapshot
        sourceItem: currentImage
        live: root.transitioning
        hideSource: root.transitioning && previousImage.status === Image.Ready && currentImage.status === Image.Ready
    }

    ShaderEffect {
        anchors.fill: parent
        visible: root.transitioning && previousImage.status === Image.Ready && currentImage.status === Image.Ready
        property var previousTexture: previousSnapshot
        property var nextTexture: currentSnapshot
        property real progress: root.transitionProgress
        property real mode: root.transitionMode
        property real viewWidth: root.width
        property real viewHeight: root.height
        property real seed: root.transitionSeed
        property color accentColor: root.transitionAccent
        fragmentShader: Qt.resolvedUrl("../shaders/wallfx.frag.qsb")
    }
}
