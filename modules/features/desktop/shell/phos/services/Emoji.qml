pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property var references: ({ "&amp;": "&", "&lt;": "<", "&gt;": ">", "&quot;": "\"", "&apos;": "'" })
    readonly property string firstFace: "😀"
    readonly property int recentLimit: 30
    readonly property int typingDelay: 140

    property bool wanted: false
    property var base: []
    property var derived: []
    property var recent: read()

    readonly property var entries: base.concat(derived)
    readonly property bool loaded: base.length > 0
    readonly property var recentEntries: recent.map(glyph => entries.find(entry => entry.glyph === glyph)).filter(Boolean)

    function read(): var {
        try {
            const parsed = JSON.parse(file.text());
            return Array.isArray(parsed) ? parsed : [];
        } catch (error) {
            return [];
        }
    }

    function plain(text: string): string {
        return text.replace(/&(?:amp|lt|gt|quot|apos);/g, reference => references[reference]);
    }

    function parse(xml: string): var {
        const found = new Map();
        const pattern = /<annotation cp="([^"]+)"( type="tts")?>([^<]*)<\/annotation>/g;
        for (let parts = pattern.exec(xml); parts !== null; parts = pattern.exec(xml)) {
            const glyph = plain(parts[1]);
            const entry = found.get(glyph) ?? found.set(glyph, { glyph: glyph, name: "", keywords: "" }).get(glyph);
            if (parts[2])
                entry.name = plain(parts[3]);
            else
                entry.keywords = plain(parts[3]).toLowerCase().split(" | ").join(" ");
        }
        const named = Array.from(found.values()).filter(entry => entry.name !== "" && !entry.name.includes("skin tone"));
        const first = Math.max(0, named.findIndex(entry => entry.glyph === firstFace));
        return named.slice(first).concat(named.slice(0, first));
    }

    function score(entry: var, words: var): real {
        const name = entry.name.toLowerCase();
        let total = 0;
        for (const word of words) {
            let rank = 0;
            if (name.startsWith(word))
                rank = 100;
            else if (name.split(/[\s:-]+/).some(part => part.startsWith(word)))
                rank = 80;
            else if (entry.keywords.split(" ").some(part => part.startsWith(word)))
                rank = 55;
            if (rank === 0)
                return 0;
            total += rank;
        }
        return total / words.length + (recent.includes(entry.glyph) ? 15 : 0);
    }

    function search(term: string, limit: int): var {
        const words = term.toLowerCase().split(/\s+/).filter(Boolean);
        if (words.length === 0)
            return recentEntries.concat(entries.filter(entry => !recent.includes(entry.glyph))).slice(0, limit);
        return entries
            .map(entry => ({ entry: entry, rank: score(entry, words) }))
            .filter(candidate => candidate.rank > 0)
            .sort((left, right) => right.rank - left.rank)
            .slice(0, limit)
            .map(candidate => candidate.entry);
    }

    function use(glyph: string, typed: bool): void {
        recent = [glyph].concat(recent.filter(candidate => candidate !== glyph)).slice(0, recentLimit);
        file.setText(JSON.stringify(recent));
        Quickshell.execDetached(["wl-copy", "--", glyph]);
        if (typed)
            Quickshell.execDetached(["wtype", "-s", String(typingDelay), "--", glyph]);
    }

    FileView {
        path: root.wanted ? Quickshell.shellPath("data/emoji.xml") : ""
        printErrors: false
        onLoaded: root.base = root.parse(text())
    }

    FileView {
        path: root.wanted ? Quickshell.shellPath("data/emoji-derived.xml") : ""
        printErrors: false
        onLoaded: root.derived = root.parse(text())
    }

    FileView {
        id: file
        path: Settings.isGreeter ? "" : `${Quickshell.env("HOME")}/.local/state/phos/emoji.json`
        blockLoading: true
        printErrors: false
    }
}
