pragma Singleton

import QtQuick
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string directory: `${Quickshell.env("HOME")}/Pictures/Wallpapers`
    readonly property string thumbnailDirectory: `${Quickshell.env("XDG_CACHE_HOME") || `${Quickshell.env("HOME")}/.cache`}/phos/wallpapers`
    readonly property string path: Look.wallpaper
    readonly property string lockPath: Look.lockWallpaper
    readonly property bool usingImage: shownPath !== ""
    readonly property bool usingLockImage: (lockPath || path) !== ""
    readonly property url source: path !== "" ? `file://${path}` : ""
    readonly property url lockSource: usingLockImage ? `file://${lockPath || path}` : ""
    readonly property alias files: folder

    property bool previewing: false
    property string previewPath: ""
    readonly property string shownPath: previewing ? previewPath : path
    readonly property url shownSource: shownPath !== "" ? `file://${shownPath}` : ""

    signal committed
    signal thumbnailsMade

    readonly property var accent: {
        let best = null;
        let bestScore = 0.08;
        for (const color of quantizer.colors) {
            const score = color.hslSaturation * (1 - Math.abs(color.hslLightness - 0.55));
            if (score > bestScore) {
                best = color;
                bestScore = score;
            }
        }
        return best;
    }
    readonly property bool hasAccent: path !== "" && accent !== null

    function animated(file: string): bool {
        return /\.(gif|webp)$/i.test(file);
    }

    function thumbnailOf(file: string): string {
        return `${thumbnailDirectory}/${file.split("/").pop()}.webp`;
    }

    function setPreview(file: string): void {
        previewPath = file;
        previewing = true;
    }

    function clearPreview(): void {
        previewing = false;
        previewPath = "";
    }

    function commit(file: string): void {
        Look.setWallpaper(file);
        clearPreview();
        committed();
    }

    function refreshThumbnails(): void {
        thumbnailer.running = true;
    }

    FolderListModel {
        id: folder
        folder: `file://${root.directory}`
        nameFilters: ["*.jpg", "*.jpeg", "*.png", "*.webp", "*.gif"]
        showDirs: false
        sortField: FolderListModel.Name
    }

    ColorQuantizer {
        id: quantizer
        source: Look.accentFromWallpaper ? root.source : ""
        depth: 3
        rescaleSize: 96
    }

    Process {
        id: thumbnailer
        command: ["phos-wallpaper-thumbs"]
        onExited: root.thumbnailsMade()
    }
}
