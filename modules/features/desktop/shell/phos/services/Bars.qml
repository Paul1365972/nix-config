pragma Singleton

import QtQuick
import Quickshell

Singleton {
    property var windows: ({})
    property var anchors: ({})
    property var overflows: ({})

    readonly property string overflowSurface: "overflow"

    function key(surface: string, screen: ShellScreen): string {
        return `${screen?.name ?? ""}/${surface}`;
    }

    function window(screen: ShellScreen): var {
        return windows[key("", screen)] ?? null;
    }

    function anchor(surface: string, screen: ShellScreen): var {
        const slot = anchors[key(surface, screen)] ?? null;
        if (slot?.overflowed && surface !== overflowSurface)
            return anchor(overflowSurface, screen);
        return slot?.shown ? slot : null;
    }

    function overflow(screen: ShellScreen): var {
        return overflows[key("", screen)] ?? [];
    }

    function displays(module: string, screen: ShellScreen): bool {
        return Look.hasModule(module) && !overflow(screen).includes(module);
    }

    function setWindow(screen: ShellScreen, window: var): void {
        windows = Object.assign({}, windows, { [key("", screen)]: window });
    }

    function setAnchor(surface: string, screen: ShellScreen, slot: var): void {
        anchors = Object.assign({}, anchors, { [key(surface, screen)]: slot });
    }

    function clearAnchor(surface: string, screen: ShellScreen, slot: var): void {
        if (anchors[key(surface, screen)] === slot)
            setAnchor(surface, screen, null);
    }

    function setOverflow(screen: ShellScreen, modules: var): void {
        overflows = Object.assign({}, overflows, { [key("", screen)]: modules });
    }
}
