import QtQuick
import qs.services

LauncherProvider {
    id: root

    hint: history.entries.length > 0 ? "Nothing copied matches" : "Nothing copied yet"
    results: asked ? history.matching(term, 60) : []

    function activate(result: var, alternate: bool): void {
        history.copy(result);
    }

    function remove(result: var): void {
        history.remove(result);
    }

    ClipboardHistory {
        id: history
        running: root.asked
    }
}
