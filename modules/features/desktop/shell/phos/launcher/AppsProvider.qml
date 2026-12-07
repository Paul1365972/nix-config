import QtQuick
import Quickshell
import qs.services
import "Match.js" as Match

LauncherProvider {
    id: root

    function score(entry: DesktopEntry): real {
        const base = Match.score(root.term, entry.name, `${entry.genericName} ${entry.keywords} ${entry.comment}`);
        return base > 0 ? base + Math.min(30, (Settings.launchCounts[entry.id] ?? 0) * 3) : 0;
    }

    results: !asked ? [] : DesktopEntries.applications.values
        .filter(entry => !entry.noDisplay)
        .map(entry => ({ entry: entry, rank: score(entry) }))
        .filter(candidate => candidate.rank > 0)
        .sort((left, right) => right.rank - left.rank || left.entry.name.localeCompare(right.entry.name))
        .slice(0, 40)
        .map(candidate => ({
            title: candidate.entry.name,
            detail: candidate.entry.comment || candidate.entry.genericName,
            image: candidate.entry.icon,
            id: candidate.entry.id,
            rank: candidate.rank
        }))

    function activate(result: var, alternate: bool): void {
        Settings.countLaunch(result.id);
        Quickshell.execDetached(["uwsm", "app", "--", `${result.id}.desktop`]);
    }
}
