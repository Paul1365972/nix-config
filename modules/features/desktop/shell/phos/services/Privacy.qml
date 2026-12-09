pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire

Singleton {
    id: root

    readonly property var kinds: ({
        screen: { label: "Screen", icon: "screen_share" },
        camera: { label: "Camera", icon: "videocam" },
        microphone: { label: "Microphone", icon: "mic" }
    })
    readonly property var order: Object.keys(kinds)
    readonly property var mediaServers: ["pipewire", "wireplumber"]

    property var cameraHolders: []

    readonly property var links: Pipewire.linkGroups.values.filter(group => kindOf(group) !== "")
    readonly property var screencasts: Pipewire.nodes.values.filter(isScreencast)
    readonly property var directCameras: cameraHolders.filter(name => !mediaServers.includes(name))
    readonly property var streams: describe(links, screencasts, directCameras)

    readonly property var activeKinds: order.filter(kind => streams.some(stream => stream.kind === kind))
    readonly property bool active: streams.length > 0
    readonly property var applications: [...new Set(streams.map(stream => stream.application))]
    readonly property string summary: applications.length === 1 ? applications[0] : `${applications.length} apps`

    function isScreencast(node: PwNode): bool {
        const producer = node.properties["application.process.binary"] || node.properties["application.name"] || "";
        return node.type === PwNodeType.VideoSource && producer.includes("xdg-desktop-portal");
    }

    function kindOf(group: PwLinkGroup): string {
        const source = group.source;
        const target = group.target;
        if (!source || !target)
            return "";
        if (source.type === PwNodeType.VideoSource)
            return isScreencast(source) ? "screen" : "camera";
        const microphone = source.type === PwNodeType.AudioSource || source.type === PwNodeType.AudioDuplex;
        return microphone && target.type === PwNodeType.AudioInStream ? "microphone" : "";
    }

    function isMeter(node: PwNode): bool {
        return node.properties["stream.monitor"] === "true" || node.properties["media.category"] === "Manager";
    }

    function titled(name: string): string {
        return name.charAt(0).toUpperCase() + name.slice(1);
    }

    function applicationOf(node: PwNode): string {
        const properties = node.properties;
        return titled(properties["application.name"] || properties["application.process.binary"] || node.description || node.nickname || node.name);
    }

    function describe(groups: var, casts: var, cameras: var): var {
        const found = new Map();
        const add = (kind, application, device, muted) => {
            const key = `${kind}/${application}/${device}`;
            if (!found.has(key))
                found.set(key, { key: key, kind: kind, application: application, device: device, muted: muted });
        };
        const viewed = new Set();
        for (const group of groups) {
            const kind = kindOf(group);
            const source = group.source;
            const target = group.target;
            if (kind === "screen")
                viewed.add(source);
            if (!target.ready || (kind === "microphone" && isMeter(target)))
                continue;
            const device = kind === "screen" ? "" : source.description || source.nickname || source.name;
            add(kind, applicationOf(target), device, kind === "microphone" && (source.audio?.muted ?? false));
        }
        for (const cast of casts) {
            if (!viewed.has(cast))
                add("screen", "An application", "", false);
        }
        for (const name of cameras)
            add("camera", titled(name), "Opened directly", false);
        return [...found.values()].sort((left, right) => order.indexOf(left.kind) - order.indexOf(right.kind) || left.application.localeCompare(right.application));
    }

    Process {
        running: true
        command: ["camera-watch"]
        stdout: SplitParser {
            onRead: line => root.cameraHolders = line.split("	").filter(Boolean)
        }
    }

    PwObjectTracker {
        objects: root.links.map(group => group.source).concat(root.links.map(group => group.target))
    }
}
