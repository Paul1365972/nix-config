import QtQuick
import qs.components
import qs.services

LauncherProvider {
    hint: !ClipboardHistory.loaded ? "" : ClipboardHistory.entries.length > 0 ? "Nothing copied matches" : "Nothing copied yet"
    results: asked ? ClipboardHistory.matching(term, 60) : []
    preview: ClipboardPreview {}

    onAskedChanged: {
        if (asked)
            ClipboardHistory.refresh();
    }

    function activate(result: var, alternate: bool): void {
        ClipboardHistory.copy(result);
    }

    function remove(result: var): void {
        ClipboardHistory.remove(result);
    }
}
