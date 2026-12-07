import QtQuick
import qs.components
import qs.services

SearchOverlay {
    id: root

    name: "clipboard"
    icon: "content_paste"
    placeholder: "Search clipboard   ·   Shift+Delete removes"
    emptyText: history.entries.length > 0 ? "No match" : "Nothing copied yet"
    rowHeight: 48
    allowRemoval: true
    results: history.matching(query, 60)

    onSelected: entry => history.copy(entry)
    onRemoveRequested: entry => history.remove(entry)

    ClipboardHistory {
        id: history
        running: true
    }
}
