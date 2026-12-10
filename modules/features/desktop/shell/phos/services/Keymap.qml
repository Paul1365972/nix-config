pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

Singleton {
    id: root

    property var symbols: ({})
    property var spellings: ({})
    property string failure: ""

    function refresh(): void {
        compiler.createObject(root, {
            command: ["phos-keymap"],
            done: (exitCode, output, complaint) => {
                root.failure = exitCode === 0 ? "" : complaint || "phos-keymap failed";
                if (exitCode === 0)
                    root.read(output);
            }
        });
    }

    function symbolAt(code: int): string {
        return (symbols[code] ?? "").toLowerCase();
    }

    function matches(pattern: var, text: string): var {
        const found = [];
        for (let match = pattern.exec(text); match !== null; match = pattern.exec(text))
            found.push(match);
        return found;
    }

    function read(keymap: string): void {
        const codes = {};
        for (const [, name, code] of matches(/^\s*<([^>]+)>\s*=\s*(\d+);/gm, keymap))
            codes[name] = Number(code);
        for (const [, alias, name] of matches(/^\s*alias\s+<([^>]+)>\s*=\s*<([^>]+)>;/gm, keymap))
            codes[alias] = codes[name];
        const named = {};
        const spelled = {};
        for (const [, name, body] of matches(/^\s*key\s+<([^>]+)>\s*\{([^}]*)\}/gm, keymap)) {
            const levels = /symbols\[(?:1|Group1)\]\s*=\s*\[([^\]]*)\]/.exec(body) ?? /(?:^|,)\s*\[([^\]]*)\]/.exec(body);
            if (levels === null || codes[name] === undefined)
                continue;
            const keysyms = levels[1].split(",").map(keysym => keysym.trim()).filter(keysym => keysym !== "");
            if (keysyms.length > 0 && keysyms[0] !== "NoSymbol")
                named[codes[name]] = keysyms[0];
            for (const keysym of keysyms)
                if (keysym !== "NoSymbol" && spelled[keysym.toLowerCase()] === undefined)
                    spelled[keysym.toLowerCase()] = keysym;
        }
        symbols = named;
        spellings = spelled;
    }

    Component.onCompleted: refresh()

    Component {
        id: compiler

        Command {}
    }
}
