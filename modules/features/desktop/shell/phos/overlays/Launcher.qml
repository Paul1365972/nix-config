pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import qs.theme
import qs.services
import qs.components

Overlay {
    id: root

    property string query: ""
    property int current: 0
    property var projects: []
    property string calculation: ""
    property string calculated: ""

    readonly property string mode: query.startsWith("=") ? "calculate" : query.startsWith(">") ? "run" : query.startsWith("/") ? "projects" : "apps"
    readonly property string term: mode === "apps" ? query.trim() : query.slice(1).trim()

    readonly property var results: {
        if (mode === "calculate")
            return calculation && calculated === term ? [{ title: calculation, detail: "Enter copies the result", icon: "calculate", action: () => Quickshell.execDetached(["wl-copy", calculation]) }] : [];
        if (mode === "run")
            return term ? [{ title: term, detail: "Run in a terminal", icon: "terminal", action: () => Quickshell.execDetached(["uwsm", "app", "--", "kitty", "--hold", "sh", "-c", term]) }] : [];
        if (mode === "projects")
            return projects.filter(path => matches(path.toLowerCase(), term.toLowerCase())).slice(0, 40).map(path => ({
                            title: path.split("/").slice(-1)[0],
                            detail: path.split("/").slice(-2, -1)[0],
                            icon: "folder_code",
                            action: () => Quickshell.execDetached(["uwsm", "app", "--", "code", path]),
                            alternative: () => Quickshell.execDetached(["uwsm", "app", "--", "kitty", "--directory", path])
                        }));
        return DesktopEntries.applications.values.filter(entry => !entry.noDisplay).map(entry => ({ entry, score: score(entry, term) })).filter(item => item.score > 0).sort((left, right) => right.score - left.score).slice(0, 40).map(item => ({
                        title: item.entry.name,
                        detail: item.entry.comment || item.entry.genericName,
                        image: item.entry.icon,
                        action: () => {
                            Settings.countLaunch(item.entry.id);
                            Quickshell.execDetached(["uwsm", "app", "--", `${item.entry.id}.desktop`]);
                        }
                    }));
    }

    function matches(text: string, pattern: string): bool {
        let position = 0;
        for (const character of pattern) {
            position = text.indexOf(character, position);
            if (position < 0)
                return false;
            position++;
        }
        return true;
    }

    function score(entry: DesktopEntry, pattern: string): real {
        const usage = Math.min(30, (Settings.launchCounts[entry.id] ?? 0) * 3);
        if (!pattern)
            return 1 + usage;
        const name = entry.name.toLowerCase();
        const lowered = pattern.toLowerCase();
        const extra = `${entry.genericName} ${entry.keywords} ${entry.comment}`.toLowerCase();
        let base = 0;
        if (name.startsWith(lowered))
            base = 100;
        else if (name.split(/[\s\-_.]/).some(word => word.startsWith(lowered)))
            base = 80;
        else if (name.includes(lowered))
            base = 60;
        else if (extra.includes(lowered))
            base = 35;
        else if (matches(name, lowered))
            base = 20;
        return base > 0 ? base + usage : 0;
    }

    function activate(alternative: bool): void {
        const result = results[current];
        if (!result)
            return;
        (alternative && result.alternative ? result.alternative : result.action)();
        Panels.overlay = "";
    }

    name: "launcher"
    onOpened: {
        query = "";
        field.text = "";
        current = 0;
        field.input.forceActiveFocus();
        if (projects.length === 0)
            projectScan.running = true;
    }
    onQueryChanged: {
        current = 0;
        if (mode === "calculate" && term) {
            if (!calculator.running)
                calculator.start(term);
        } else {
            calculation = "";
        }
    }

    Process {
        id: calculator

        property string expression

        function start(text: string): void {
            expression = text;
            command = ["qalc", "--terse", text];
            running = true;
        }

        stdout: StdioCollector {
            onStreamFinished: {
                root.calculation = text.trim();
                root.calculated = calculator.expression;
            }
        }
        onExited: {
            if (root.mode === "calculate" && root.term && root.term !== expression)
                start(root.term);
        }
    }

    Process {
        id: projectScan

        command: ["find", `${Quickshell.env("HOME")}/Programming`, "-mindepth", "2", "-maxdepth", "2", "-type", "d", "-not", "-name", ".*"]
        stdout: StdioCollector {
            onStreamFinished: root.projects = text.trim().split("\n").filter(line => line !== "").sort()
        }
    }

    Box {
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height * 0.16
        width: 640
        height: column.implicitHeight + 24
        radius: Theme.radiusLarge
        color: Theme.panel
        border.width: 1
        border.color: Qt.alpha(Theme.outline, 0.9)

        ColumnLayout {
            id: column

            anchors.fill: parent
            anchors.margins: 12
            spacing: 10

            Field {
                id: field

                Layout.fillWidth: true
                implicitHeight: 50
                icon: root.mode === "calculate" ? "calculate" : root.mode === "run" ? "terminal" : root.mode === "projects" ? "folder_code" : "search"
                placeholder: "Search apps   ·   = calculate   ·   > run   ·   / projects"
                onTextChanged: root.query = text
                onAccepted: root.activate(false)
                input.Keys.onPressed: event => {
                    if (event.key === Qt.Key_Down || (event.key === Qt.Key_J && event.modifiers & Qt.ControlModifier) || event.key === Qt.Key_Tab) {
                        root.current = Math.min(root.results.length - 1, root.current + 1);
                        event.accepted = true;
                    } else if (event.key === Qt.Key_Up || (event.key === Qt.Key_K && event.modifiers & Qt.ControlModifier) || event.key === Qt.Key_Backtab) {
                        root.current = Math.max(0, root.current - 1);
                        event.accepted = true;
                    } else if (event.key === Qt.Key_Return && event.modifiers & Qt.ShiftModifier) {
                        root.activate(true);
                        event.accepted = true;
                    } else if (event.key === Qt.Key_Escape) {
                        Panels.overlay = "";
                        event.accepted = true;
                    }
                }
            }

            ListView {
                id: list

                Layout.fillWidth: true
                Layout.preferredHeight: Math.min(contentHeight, 7 * 56)
                visible: count > 0
                clip: true
                model: root.results
                currentIndex: root.current
                highlightMoveDuration: Theme.durationFast
                boundsBehavior: Flickable.StopAtBounds
                highlight: Box {
                    radius: Theme.radius
                    color: Theme.surfaceHigh
                }

                delegate: MouseArea {
                    id: row

                    required property var modelData
                    required property int index

                    width: list.width
                    height: 56
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onPositionChanged: root.current = index
                    onClicked: root.activate(false)

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 12
                        spacing: 14

                        Item {
                            Layout.preferredWidth: 34
                            Layout.preferredHeight: 34

                            IconImage {
                                anchors.fill: parent
                                visible: row.modelData.image !== undefined
                                source: row.modelData.image !== undefined ? Quickshell.iconPath(row.modelData.image, "application-x-executable") : ""
                            }

                            Icon {
                                anchors.centerIn: parent
                                visible: row.modelData.icon !== undefined
                                name: row.modelData.icon ?? ""
                                size: 26
                                color: Theme.accent
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 1

                            Txt {
                                Layout.fillWidth: true
                                text: row.modelData.title
                                font.pixelSize: Theme.fontBody + 1
                                font.weight: Font.Medium
                            }

                            Txt {
                                Layout.fillWidth: true
                                visible: text !== ""
                                text: row.modelData.detail ?? ""
                                color: Theme.textMuted
                                font.pixelSize: Theme.fontSmall
                            }
                        }

                        Icon {
                            visible: row.index === root.current
                            name: "keyboard_return"
                            size: 18
                            color: Theme.textFaint
                        }
                    }
                }
            }
        }
    }
}
