import QtQuick
import Quickshell
import Quickshell.Io
import "LookModel.js" as LookModel
import "../bar/Modules.js" as Modules
import "../desktop/Widgets.js" as Widgets

Scope {
    id: root

    function keys(entries: var): string {
        return (entries ?? []).map(entry => entry.key).join(", ") || "none";
    }

    function withFace(entry: var, key: string, apply: var): string {
        if (!entry)
            return "unknown id";
        if (!(entry.faces ?? []).some(face => face.key === key))
            return `unknown face, it offers: ${keys(entry.faces)}`;
        apply(key);
        return "";
    }

    function withOption(entry: var, key: string, text: string, apply: var): string {
        if (!entry)
            return "unknown id";
        const option = (entry.options ?? []).find(candidate => candidate.key === key);
        if (!option)
            return `unknown option, it offers: ${keys(entry.options)}`;
        const value = LookModel.parsed(option, text);
        if (!LookModel.accepts(option, value))
            return option.type === "choice" ? `unknown choice, it offers: ${keys(option.choices)}` : `not a ${option.type}`;
        apply(value);
        return "";
    }

    IpcHandler {
        target: "module"

        function reveal(id: string, zone: string): string {
            if (!Modules.find(id))
                return "unknown id";
            if (!LookModel.zoneNames.includes(zone))
                return `unknown zone, the bar has: ${LookModel.zoneNames.join(", ")}`;
            Look.showModule(id, zone);
            return "";
        }

        function hide(id: string): string {
            if (!Modules.find(id))
                return "unknown id";
            Look.hideModule(id);
            return "";
        }

        function face(id: string, key: string): string {
            return root.withFace(Modules.find(id), key, chosen => Look.setModuleFace(id, chosen));
        }

        function option(id: string, key: string, value: string): string {
            return root.withOption(Modules.find(id), key, value, chosen => Look.setModuleOption(id, key, chosen));
        }
    }

    IpcHandler {
        target: "widget"

        function reveal(id: string): string {
            if (!Widgets.find(id))
                return "unknown id";
            Look.setWidgetVisible(id, true);
            return "";
        }

        function hide(id: string): string {
            if (!Widgets.find(id))
                return "unknown id";
            Look.setWidgetVisible(id, false);
            return "";
        }

        function face(id: string, key: string): string {
            return root.withFace(Widgets.find(id), key, chosen => Look.setWidgetFace(id, chosen));
        }

        function option(id: string, key: string, value: string): string {
            return root.withOption(Widgets.find(id), key, value, chosen => Look.setWidgetOption(id, key, chosen));
        }
    }
}
