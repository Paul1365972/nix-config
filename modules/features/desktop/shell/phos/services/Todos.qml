pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property alias items: store.items
    readonly property int remainingCount: items.filter(entry => !entry.done).length
    readonly property int doneCount: items.filter(entry => entry.done).length

    function add(text: string): void {
        const cleaned = text.trim();
        if (cleaned === "")
            return;
        store.items = [...store.items, { text: cleaned, done: false }];
    }

    function toggle(index: int): void {
        if (index < 0 || index >= store.items.length)
            return;
        store.items = store.items.map((entry, idx) => idx === index ? { text: entry.text, done: !entry.done } : entry);
    }

    function remove(index: int): void {
        store.items = store.items.filter((_, idx) => idx !== index);
    }

    function clearDone(): void {
        store.items = store.items.filter(entry => !entry.done);
    }

    FileView {
        path: `${Quickshell.env("HOME")}/.local/state/phos/todos.json`
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onAdapterUpdated: {
            if (!Settings.isGreeter)
                writeAdapter();
        }
        onLoadFailed: error => {
            if (!Settings.isGreeter && error === FileViewError.FileNotFound)
                writeAdapter();
        }

        JsonAdapter {
            id: store
            property var items: [
                { text: "Try Super+T to change the whole look", done: false },
                { text: "Hit Super+D for Bento Hub", done: false },
                { text: "Add custom wallpapers to ~/Pictures/Wallpapers", done: false }
            ]
        }
    }
}
