pragma Singleton

import QtQuick
import Qt.labs.folderlistmodel
import Quickshell
import qs.theme

Singleton {
    id: root

    readonly property string directory: `${Quickshell.env("HOME")}/Pictures/Wallpapers`
    readonly property bool usingImage: Settings.wallpaper !== ""
    readonly property url source: usingImage ? `file://${Settings.wallpaper}` : ""
    readonly property alias files: folder

    readonly property bool hasAccent: usingImage && accentCandidate.score > 0.08
    readonly property color accent: Qt.hsla(accentCandidate.hue, Math.max(accentCandidate.saturation, 0.55), Theme.scheme.dark ? 0.72 : 0.44, 1)

    readonly property var accentCandidate: {
        let best = { hue: 0, saturation: 0, score: 0 };
        const colors = quantizer.colors;
        for (let index = 0; index < colors.length; index++) {
            const candidate = colors[index];
            const score = candidate.hslSaturation * (1 - Math.abs(candidate.hslLightness - 0.55));
            if (score > best.score)
                best = { hue: Math.max(candidate.hslHue, 0), saturation: candidate.hslSaturation, score };
        }
        return best;
    }

    function choose(path: string): void {
        Settings.wallpaper = path;
    }

    FolderListModel {
        id: folder

        folder: `file://${root.directory}`
        nameFilters: ["*.jpg", "*.jpeg", "*.png", "*.webp"]
        showDirs: false
        sortField: FolderListModel.Name
    }

    ColorQuantizer {
        id: quantizer

        source: root.source
        depth: 3
        rescaleSize: 96
    }
}
