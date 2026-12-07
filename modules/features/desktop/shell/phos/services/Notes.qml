pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property alias items: store.items

    readonly property var tones: ["accent", "secondary", "warning", "banner", "bannerSecondary", "power"]
    readonly property var spots: [0, 1, 2, 3, 4, 5].map(index => ({ x: 4 + (index % 3) * 132, y: 4 + Math.floor(index / 3) * 112 }))
    readonly property string idsJson: JSON.stringify(items.map(note => note.id))
    readonly property var ids: JSON.parse(idsJson)
    readonly property int count: items.length
    readonly property int highest: items.reduce((top, note) => Math.max(top, note.z), 0)

    function find(id: string): var {
        return items.find(note => note.id === id) ?? null;
    }

    function change(id: string, patch: var): void {
        items = items.map(note => note.id === id ? Object.assign({}, note, patch) : note);
    }

    function freeSpot(): var {
        const taken = spot => items.some(note => Math.abs(note.x - spot.x) < 60 && Math.abs(note.y - spot.y) < 56);
        const drift = 20 + (count % 5) * 24;
        return spots.find(spot => !taken(spot)) ?? { x: drift, y: drift };
    }

    function add(text: string): string {
        const id = `n${Date.now().toString(36)}`;
        const spot = freeSpot();
        items = items.concat([{ id: id, text: text, tone: tones[count % tones.length], x: spot.x, y: spot.y, z: highest + 1 }]);
        return id;
    }

    function write(id: string, text: string): void {
        if (find(id)?.text !== text)
            change(id, { text: text });
    }

    function move(id: string, x: real, y: real): void {
        change(id, { x: Math.round(x), y: Math.round(y) });
    }

    function raise(id: string): void {
        if (find(id)?.z < highest)
            change(id, { z: highest + 1 });
    }

    function cycleTone(id: string): void {
        change(id, { tone: tones[(tones.indexOf(find(id)?.tone) + 1) % tones.length] });
    }

    function remove(id: string): void {
        items = items.filter(note => note.id !== id);
    }

    StateFile {
        name: "notes"

        JsonAdapter {
            id: store
            property var items: [
                { id: "welcome", text: "Click to write.\nDrag the strip to move.", tone: "accent", x: 4, y: 4, z: 1 }
            ]
        }
    }

    IpcHandler {
        target: "notes"

        function add(text: string): string { return root.add(text); }
    }
}
