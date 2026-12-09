import QtQuick
import qs.components
import qs.services

SearchOverlay {
    name: "clipboard"
    icon: "content_paste"
    placeholder: "Search clipboard   ·   Enter pastes, Shift+Enter only copies, Shift+Delete removes"
    emptyText: !ClipboardHistory.loaded ? "" : ClipboardHistory.entries.length > 0 ? "No match" : "Nothing copied yet"
    leadingWidth: 56
    allowRemoval: true
    results: ClipboardHistory.matching(query, 60)
    preview: ClipboardPreview {}

    Component.onCompleted: ClipboardHistory.refresh()
    onSelected: (entry, alternate) => alternate ? ClipboardHistory.copy(entry) : ClipboardHistory.paste(entry)
    onRemoveRequested: entry => ClipboardHistory.remove(entry)
}
