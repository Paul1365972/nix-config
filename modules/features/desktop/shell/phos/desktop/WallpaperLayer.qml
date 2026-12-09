import QtQuick
import Quickshell
import qs.theme
import qs.services

Item {
    id: root

    required property ShellScreen screen
    property bool animated: true

    readonly property string activeMode: {
        if (Settings.wallpaperTransition === "contagion" || Settings.wallpaperTransition === "scan")
            return Settings.wallpaperTransition;
        return Theme.look.transitionDefault ?? "scan";
    }
    readonly property bool hasImage: displayedSource.toString() !== ""
    readonly property bool moving: Wallpapers.animated(displayedSource.toString())
    readonly property bool imagesReady: previousImage.status === Image.Ready && currentImage.status === Image.Ready
    readonly property url visibleSource: (transitioning || blending) && currentImage.status !== Image.Ready ? outgoingSource : displayedSource
    readonly property bool imageShown: hasImage && (moving ? movingImage.status === AnimatedImage.Ready : currentImage.status === Image.Ready || previousImage.visible && previousImage.status === Image.Ready)

    property url displayedSource
    property url outgoingSource
    property bool browsing: false
    property bool transitioning: false
    property bool blending: false
    property real transitionProgress: 1
    property real blendProgress: 1
    property real transitionSeed: 1
    property color transitionAccent: Theme.accent
    property real transitionMode: 0

    function settle(): void {
        transitionAnimation.stop();
        blendAnimation.stop();
        transitioning = false;
        blending = false;
        blendProgress = 1;
        outgoingSource = "";
    }

    function play(from: url, to: url, blend: bool): void {
        transitionAnimation.stop();
        blendAnimation.stop();
        const ends = [from.toString(), to.toString()];
        const animates = !ends.includes("") && !ends.some(end => Wallpapers.animated(end)) && !Shell.powerSaving;
        outgoingSource = animates ? from : "";
        displayedSource = to;
        blending = animates && blend;
        blendProgress = blending ? 0 : 1;
        transitioning = animates && !blend;
        if (transitioning) {
            transitionAccent = Theme.accent;
            transitionMode = activeMode === "scan" ? 1 : 0;
            transitionSeed = Math.random() * 97 + 1;
            transitionProgress = 0;
        }
        start();
    }

    function start(): void {
        if (previousImage.status !== Image.Ready || currentImage.status !== Image.Ready)
            return;
        if (transitioning && !transitionAnimation.running)
            transitionAnimation.restart();
        if (blending && !blendAnimation.running)
            blendAnimation.restart();
    }

    function show(next: url): void {
        const soft = Wallpapers.previewing || browsing;
        browsing = Wallpapers.previewing;
        if (next.toString() !== displayedSource.toString())
            play(visibleSource, next, soft);
    }

    function flourish(): void {
        if (!transitioning)
            play(blending ? outgoingSource : displayedSource, displayedSource, false);
    }

    Component.onCompleted: {
        displayedSource = Wallpapers.shownSource;
        browsing = Wallpapers.previewing;
    }

    Connections {
        target: Wallpapers
        function onShownSourceChanged(): void { root.show(Wallpapers.shownSource); }
        function onCommitted(): void { root.flourish(); }
    }

    NumberAnimation {
        id: transitionAnimation
        target: root
        property: "transitionProgress"
        from: 0
        to: 1
        duration: root.transitionMode > 0.5 ? 650 : 1200
        easing.type: root.transitionMode > 0.5 ? Easing.InOutCubic : Easing.Linear
        onFinished: root.settle()
    }

    NumberAnimation {
        id: blendAnimation
        target: root
        property: "blendProgress"
        from: 0
        to: 1
        duration: 180
        easing.type: Easing.OutCubic
        onFinished: root.settle()
    }

    Image {
        id: previousImage
        anchors.fill: parent
        visible: root.transitioning || root.blending
        source: root.outgoingSource
        sourceSize.width: root.screen.width * root.screen.devicePixelRatio
        sourceSize.height: root.screen.height * root.screen.devicePixelRatio
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        onStatusChanged: root.start()
    }

    Image {
        id: currentImage
        anchors.fill: parent
        visible: root.hasImage && !root.moving
        opacity: root.blending ? root.blendProgress : 1
        source: root.moving ? "" : root.displayedSource
        sourceSize.width: root.screen.width * root.screen.devicePixelRatio
        sourceSize.height: root.screen.height * root.screen.devicePixelRatio
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        onStatusChanged: root.start()
    }

    AnimatedImage {
        id: movingImage
        anchors.fill: parent
        visible: root.hasImage && root.moving
        source: root.moving ? root.displayedSource : ""
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        playing: visible && root.animated && !Shell.powerSaving
    }

    ShaderEffectSource {
        id: previousSnapshot
        sourceItem: previousImage
        live: root.transitioning
        hideSource: root.transitioning && root.imagesReady
    }

    ShaderEffectSource {
        id: currentSnapshot
        sourceItem: currentImage
        live: root.transitioning
        hideSource: root.transitioning && root.imagesReady
    }

    ShaderEffect {
        anchors.fill: parent
        visible: root.transitioning && root.imagesReady
        property var previousTexture: previousSnapshot
        property var nextTexture: currentSnapshot
        property real progress: root.transitionProgress
        property real mode: root.transitionMode
        property real viewWidth: root.width
        property real viewHeight: root.height
        property real seed: root.transitionSeed
        property real shear: Math.tan((Theme.look.ribbonSkew || -12) * Math.PI / 180)
        property color accentColor: root.transitionAccent
        fragmentShader: Qt.resolvedUrl("../shaders/wallfx.frag.qsb")
    }
}
