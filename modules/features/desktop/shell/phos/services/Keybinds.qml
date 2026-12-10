pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import "../keybinds/KeyboardLayout.js" as Board

Singleton {
    id: root

    readonly property string separator: " @ "

    property var live: []
    property bool loaded: false
    property var overrides: read()
    property string failure: ""

    readonly property var binds: describe(live, overrides)
    readonly property var groups: grouped(binds)
    readonly property bool overridden: Object.keys(overrides).length > 0
    readonly property bool unapplied: loaded && binds.some(bind => bind.pending)

    function read(): var {
        try {
            const parsed = JSON.parse(file.text());
            return parsed !== null && typeof parsed === "object" ? parsed : {};
        } catch (error) {
            return {};
        }
    }

    function entry(description: string, chord: string, standard: string, flags: var): var {
        const cut = description.indexOf(": ");
        const keys = chord === "" ? { mask: 0, key: "" } : Board.parsed(chord);
        const id = `${description}${separator}${standard}`;
        return Object.assign({
            id: id,
            description: description,
            group: cut < 0 ? "Other" : description.slice(0, cut),
            label: cut < 0 ? description : description.slice(cut + 2),
            mask: keys.mask,
            key: keys.key,
            chord: chord,
            standard: Board.parsed(standard),
            changed: chord !== standard,
            unbound: chord === "",
            pending: false,
            fixed: false
        }, flags);
    }

    function describe(binds: var, chosen: var): var {
        const wanted = Object.keys(chosen).map(id => {
            const cut = id.lastIndexOf(separator);
            const keys = chosen[id] === "" ? null : Board.parsed(chosen[id]);
            return { description: id.slice(0, cut), standard: id.slice(cut + separator.length), chord: keys ? Board.chord(keys.mask, keys.key) : "", met: false };
        });
        const bound = binds.filter(bind => bind.has_description && bind.submap === "").map(bind => {
            const chord = Board.chord(bind.modmask & Board.modifierMask, bind.key !== "" ? bind.key : Keymap.symbolAt(bind.keycode) || `code:${bind.keycode}`);
            const override = wanted.find(candidate => !candidate.met && candidate.chord === chord && candidate.description === bind.description);
            if (override)
                override.met = true;
            return entry(bind.description, chord, override?.standard ?? chord, { fixed: bind.mouse || bind.key.startsWith("mouse") });
        });
        for (const candidate of bound)
            candidate.pending = !candidate.changed && chosen[candidate.id] !== undefined;
        return bound.concat(wanted
            .filter(candidate => candidate.chord === "" && !bound.some(bind => bind.id === `${candidate.description}${separator}${candidate.standard}`))
            .map(candidate => entry(candidate.description, "", candidate.standard, {})));
    }

    function grouped(binds: var): var {
        const sections = [];
        for (const bind of binds) {
            const section = sections.find(candidate => candidate.title === bind.group) ?? sections[sections.push({ title: bind.group, rows: [] }) - 1];
            const row = section.rows.find(candidate => candidate.label === bind.label) ?? section.rows[section.rows.push({ label: bind.label, binds: [] }) - 1];
            row.binds.push(bind);
        }
        return sections;
    }

    function find(id: string): var {
        return binds.find(bind => bind.id === id) ?? null;
    }

    function conflicts(mask: int, key: string, exceptId: string): var {
        const chord = Board.chord(mask, key);
        return binds.filter(bind => bind.id !== exceptId && !bind.unbound && bind.chord === chord);
    }

    function store(next: var): void {
        overrides = next;
        failure = "";
        file.setText(JSON.stringify(next, null, 4));
    }

    function choose(changes: var): void {
        const next = Object.assign({}, overrides);
        for (const change of changes) {
            const bind = find(change.id);
            if (!bind)
                continue;
            const standard = Board.chord(bind.standard.mask, bind.standard.key);
            if (change.key !== "" && Board.chord(change.mask, change.key) === standard)
                delete next[bind.id];
            else
                next[bind.id] = change.key === "" ? "" : Board.written(change.mask, change.key);
        }
        store(next);
    }

    function assign(id: string, mask: int, key: string, takeOver: bool): void {
        const taken = takeOver ? conflicts(mask, key, id).map(bind => ({ id: bind.id, mask: 0, key: "" })) : [];
        choose(taken.concat([{ id: id, mask: mask, key: key }]));
    }

    function unbind(id: string): void {
        choose([{ id: id, mask: 0, key: "" }]);
    }

    function reset(id: string): void {
        const next = Object.assign({}, overrides);
        delete next[id];
        store(next);
    }

    function resetAll(): void {
        store({});
    }

    function refresh(): void {
        reader.running = true;
        Keymap.refresh();
    }

    function renamed(chosen: var): var {
        const next = {};
        for (const id of Object.keys(chosen)) {
            const keys = Board.parsed(chosen[id]);
            const code = /^code:(\d+)$/.exec(keys.key);
            const key = code === null ? "" : Keymap.symbolAt(Number(code[1]));
            const standard = Board.parsed(id.slice(id.lastIndexOf(separator) + separator.length));
            if (key === "")
                next[id] = chosen[id];
            else if (Board.chord(keys.mask, key) !== Board.chord(standard.mask, standard.key))
                next[id] = Board.written(keys.mask, key);
        }
        return next;
    }

    function evaluate(code: string, done: var): void {
        job.createObject(root, { command: ["hyprctl", "eval", code], done: done });
    }

    Connections {
        target: Keymap

        function onSymbolsChanged(): void {
            const next = root.renamed(root.overrides);
            if (JSON.stringify(next) !== JSON.stringify(root.overrides))
                root.store(next);
        }
    }

    FileView {
        id: file
        path: Settings.isGreeter ? "" : `${Quickshell.env("HOME")}/.local/state/phos/keybinds.json`
        blockLoading: true
        printErrors: false
        onSaved: root.evaluate("require(\"keybinds\").apply()", (exitCode, output) => {
            root.failure = exitCode === 0 && output === "ok" ? "" : output.split("\n")[0] || "Hyprland did not answer";
            reader.running = true;
        })
    }

    Process {
        id: reader
        command: ["hyprctl", "binds", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.live = JSON.parse(text);
                    root.loaded = true;
                } catch (error) {
                    root.live = [];
                }
            }
        }
    }

    Component {
        id: job

        Command {}
    }
}
