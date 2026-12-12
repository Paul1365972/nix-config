pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import qs.theme
import "RelativeTime.js" as RelativeTime

Singleton {
    id: root

    property int readers: 0
    property int watchers: 0
    property var state: null
    property var systemLinks: []
    property var runs: []

    readonly property var bootParts: ["kernel", "initrd", "kernel-modules"]
    readonly property var faces: ({
        current: { label: "Up to date", icon: "check_circle", severity: "calm" },
        evaluating: { label: "Evaluating", icon: "sync", severity: "calm" },
        building: { label: "Building", icon: "sync", severity: "calm" },
        deploying: { label: "Switching", icon: "sync", severity: "calm" },
        failed: { label: "Failed", notice: "Deploy failed", icon: "error", severity: "error" },
        suspended: { label: "Paused", notice: "Deploy paused", icon: "pause_circle", severity: "warning" },
        behind: { label: "Queued", notice: "Deploy queued", icon: "schedule", severity: "calm" },
        reboot: { label: "Restart pending", notice: "Restart pending", icon: "update", severity: "warning" },
        unknown: { label: "No agent", icon: "cloud_off", severity: "warning" }
    })

    readonly property bool available: state !== null
    readonly property string hostName: state?.builder?.hostname ?? ""
    readonly property var repositoryStatus: state?.fetcher?.git_repository_status ?? null
    readonly property var remote: repositoryStatus?.remotes?.[0] ?? null
    readonly property string repository: String(remote?.url ?? "").match(/github\.com[:\/](.+?)(\.git)?$/)?.[1] ?? ""
    readonly property string branch: remote?.main?.name ?? "main"
    readonly property string mainCommit: remote?.main?.commit_id ?? ""
    readonly property string targetCommit: repositoryStatus?.selected_commit_id || mainCommit
    readonly property var fetchedAt: RelativeTime.parse(remote?.fetched_at)

    readonly property var generation: state?.builder?.generation ?? null
    readonly property var latest: deployment(state?.deployer?.deployment)
    readonly property var history: (state?.store?.deployments ?? []).map(deployment).filter(entry => entry.commit !== "")
        .sort((left, right) => (right.endedAt ?? 0) - (left.endedAt ?? 0))
    readonly property var applied: latest.succeeded && latest.commit !== "" ? latest : history.find(entry => entry.succeeded) ?? deployment(null)
    readonly property bool upToDate: applied.commit !== "" && applied.commit === targetCommit

    readonly property bool running: phase === "evaluating" || phase === "building" || phase === "deploying"
    readonly property string phase: {
        if (!available)
            return "unknown";
        if (state.builder?.is_evaluating)
            return "evaluating";
        if (state.builder?.is_building)
            return "building";
        if (state.deployer?.is_deploying)
            return "deploying";
        if (failure !== null)
            return "failed";
        if (state.is_suspended)
            return "suspended";
        return upToDate ? "current" : "behind";
    }
    readonly property var failure: {
        const stages = [
            [generation?.eval_status, generation?.eval_err, "Evaluation failed"],
            [generation?.build_status, generation?.build_err, "Build failed"],
            [state?.deployer?.deployment?.status, state?.deployer?.deployment?.error_msg, "Switch failed"]
        ];
        const failed = stages.find(stage => stage[0] === "failed");
        if (!failed)
            return null;
        const lines = String(failed[1] ?? "").split("\n").map(line => line.trim()).filter(Boolean);
        const from = lines.reduce((last, line, index) => line.startsWith("error:") ? index : last, 0);
        return { title: failed[2], detail: lines.slice(from, from + 4).join("\n") };
    }
    readonly property var steps: {
        const build = generation?.build_status ?? "";
        const evaluation = generation?.eval_status ?? "";
        const last = state?.deployer?.deployment ?? null;
        const switched = generation?.uuid && last?.generation?.uuid === generation.uuid ? last.status : "";
        const stage = (status, active, finished) => status === "failed" ? "failed" : active ? "running" : status === finished ? "done" : "waiting";
        return [
            { label: "Evaluate", state: stage(evaluation, phase === "evaluating", "evaluated") },
            { label: "Build", state: stage(build, phase === "building", "built") },
            { label: "Switch", state: stage(switched, phase === "deploying", "done") }
        ];
    }

    readonly property bool rebootPending: systemLinks.length === bootParts.length * 2
        && systemLinks.slice(0, bootParts.length).join() !== systemLinks.slice(bootParts.length).join()
    readonly property string attention: phase === "unknown" ? "" : phase !== "current" ? phase : rebootPending ? "reboot" : ""
    readonly property var face: faces[attention || phase]
    readonly property color tint: tintOf(face)

    readonly property var checks: {
        const relevant = runs.filter(run => run.headSha === mainCommit);
        if (relevant.length === 0)
            return null;
        const unfinished = relevant.find(run => run.status !== "completed");
        const broken = relevant.find(run => !["success", "skipped", "neutral"].includes(run.conclusion));
        const shown = unfinished ?? broken ?? relevant[0];
        return {
            state: unfinished ? "running" : broken ? "failed" : "passed",
            label: unfinished ? "Checks running" : broken ? `${broken.workflowName} ${broken.conclusion}` : "Checks passed",
            url: shown.url ?? ""
        };
    }

    onWatchersChanged: {
        if (watchers > 0)
            refresh();
    }

    function tintOf(given: var): color {
        return ({ warning: Theme.warning, error: Theme.error })[given.severity] ?? Theme.accent;
    }

    function subject(message: var): string {
        return String(message ?? "").split("\n")[0];
    }

    function deployment(given: var): var {
        const git = given?.generation?.source?.git ?? {};
        const endedAt = RelativeTime.parse(given?.ended_at);
        return {
            key: `${git.selected_commit_id ?? ""}@${endedAt?.getTime() ?? 0}`,
            commit: git.selected_commit_id ?? "",
            shortCommit: String(git.selected_commit_id ?? "").slice(0, 7),
            subject: subject(git.selected_commit_msg),
            endedAt: endedAt,
            operation: given?.operation ?? "",
            succeeded: given?.status === "done",
            failed: given?.status === "failed"
        };
    }

    function refresh(): void {
        agent.running = true;
        links.running = true;
    }

    function fetch(): void {
        job.createObject(root, { command: ["comin", "fetch"], done: () => refresh() });
    }

    Timer {
        interval: root.running || root.watchers > 0 ? 5000 : 60000
        running: root.readers + root.watchers + Activity.readers > 0 || root.running
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }

    Timer {
        interval: 60000
        running: root.watchers > 0 && root.repository !== ""
        repeat: true
        triggeredOnStart: true
        onTriggered: pipeline.running = true
    }

    Process {
        id: agent
        command: ["comin", "status", "--json"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.state = JSON.parse(text);
                } catch (error) {
                    root.state = null;
                }
            }
        }
    }

    Process {
        id: links
        command: ["readlink", "--"].concat(root.bootParts.map(part => `/run/booted-system/${part}`), root.bootParts.map(part => `/run/current-system/${part}`))
        stdout: StdioCollector {
            onStreamFinished: root.systemLinks = text.trim().split("\n").filter(Boolean)
        }
    }

    Process {
        id: pipeline
        command: ["gh", "run", "list", "--repo", root.repository, "--branch", root.branch, "--limit", "12",
            "--json", "status,conclusion,headSha,workflowName,url"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.runs = JSON.parse(text);
                } catch (error) {
                    root.runs = [];
                }
            }
        }
    }

    Component {
        id: job

        Command {}
    }

    ActivitySource {
        active: root.running
        activity: ({
            id: "deploy", icon: "sync", label: root.face.label, detail: root.hostName, busy: true, urgency: 1,
            progress: root.steps.filter(step => step.state === "done").length / root.steps.length,
            primary: { icon: "open_in_new", label: "Open", run: () => Shell.toggle("deploy", Shell.focusedScreen) }
        })
    }

    IpcHandler {
        target: "deploy"

        function fetch(): void {
            root.fetch();
        }
    }
}
