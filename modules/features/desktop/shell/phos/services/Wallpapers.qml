pragma Singleton

import QtQuick
import Qt.labs.folderlistmodel
import Quickshell

Singleton {
    id: root

    readonly property string directory: `${Quickshell.env("HOME")}/Pictures/Wallpapers`
    readonly property string path: Settings.wallpapers[Settings.rice] ?? ""
    readonly property string lockPath: Settings.lockWallpapers[Settings.rice] ?? ""
    readonly property bool usingImage: path !== ""
    readonly property bool usingLockImage: (lockPath || path) !== ""
    readonly property bool animatedImage: /\.(gif|webp)$/i.test(path)
    readonly property url source: usingImage ? `file://${path}` : ""
    readonly property url lockSource: usingLockImage ? `file://${lockPath || path}` : ""
    readonly property alias files: folder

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
    readonly property bool hasAccent: usingImage && accent !== null

    FolderListModel {
        id: folder
        folder: `file://${root.directory}`
        nameFilters: ["*.jpg", "*.jpeg", "*.png", "*.webp", "*.gif"]
        showDirs: false
        sortField: FolderListModel.Name
    }

    ColorQuantizer {
        id: quantizer
        source: Settings.accentFromWallpaper ? root.source : ""
        depth: 3
        rescaleSize: 96
    }
}
