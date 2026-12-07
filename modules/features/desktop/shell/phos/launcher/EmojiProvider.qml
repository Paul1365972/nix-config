import QtQuick
import qs.services

LauncherProvider {
    hint: Emoji.loaded ? "No emoji matches" : "Loading emoji…"
    results: asked ? Emoji.search(term, 120).map(entry => ({ title: entry.name, detail: entry.keywords, glyph: entry.glyph })) : []

    onAskedChanged: {
        if (asked)
            Emoji.wanted = true;
    }

    function activate(result: var, alternate: bool): void {
        Emoji.use(result.glyph, !alternate);
    }
}
