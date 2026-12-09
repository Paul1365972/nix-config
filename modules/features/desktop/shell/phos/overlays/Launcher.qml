pragma ComponentBehavior: Bound

import QtQuick
import qs.components
import qs.services
import qs.launcher
import "../launcher/Providers.js" as Providers

SearchOverlay {
    id: root

    readonly property var chosen: Providers.asked(query)
    readonly property string term: (chosen ? query.slice(chosen.prefix.length) : query).trim()
    readonly property int limit: 50

    function slotOf(provider: var): Loader {
        for (let index = 0; index < slots.count; index++) {
            const slot = slots.itemAt(index);
            if (slot?.modelData.key === provider.key)
                return slot;
        }
        return null;
    }

    function adopt(): void {
        if (LauncherQuery.pending === "")
            return;
        fill(LauncherQuery.pending);
        LauncherQuery.pending = "";
    }

    name: "launcher"
    icon: chosen?.icon ?? "search"
    placeholder: chosen?.placeholder ?? "Search apps, windows and actions   ·   25m starts a timer"
    columns: chosen?.columns ?? 1
    leadingWidth: chosen?.leadingWidth ?? 34
    preview: chosen ? (slotOf(chosen)?.item?.preview ?? null) : null
    allowRemoval: chosen?.removal ?? false
    legend: Providers.prefixed
    legendKey: chosen?.key ?? ""
    emptyText: chosen ? (slotOf(chosen)?.item?.hint ?? "") : term !== "" ? "No match" : ""
    results: {
        const found = [];
        for (let index = 0; index < slots.count; index++) {
            const slot = slots.itemAt(index);
            if (!slot?.item || !slot.asked)
                continue;
            for (const result of slot.item.results)
                found.push(Object.assign({}, result, { provider: slot.item, rank: (result.rank ?? 0) + (slot.modelData.boost ?? 0) }));
        }
        return chosen ? found : found.sort((left, right) => right.rank - left.rank).slice(0, limit);
    }

    Component.onCompleted: adopt()
    onSelected: (result, alternate) => result.provider.activate(result, alternate)
    onRemoveRequested: result => result.provider.remove(result)

    Connections {
        target: LauncherQuery

        function onPendingChanged(): void {
            root.adopt();
        }
    }

    Repeater {
        id: slots
        model: Providers.list

        Loader {
            id: slot

            required property var modelData
            readonly property bool exclusive: root.chosen?.key === modelData.key
            readonly property bool asked: exclusive || (root.chosen === null && modelData.boost !== undefined)

            source: Qt.resolvedUrl(`../launcher/${modelData.component}.qml`)

            Binding {
                target: slot.item
                property: "asked"
                value: slot.asked
            }

            Binding {
                target: slot.item
                property: "exclusive"
                value: slot.exclusive
            }

            Binding {
                target: slot.item
                property: "term"
                value: slot.asked ? root.term : ""
            }
        }
    }
}
