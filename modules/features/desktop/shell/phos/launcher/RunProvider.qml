import QtQuick
import Quickshell

LauncherProvider {
    results: asked && term !== "" ? [{ title: term, detail: "Run in a terminal", icon: "terminal" }] : []

    function activate(result: var, alternate: bool): void {
        Quickshell.execDetached(["uwsm", "app", "--", "kitty", "--hold", "sh", "-c", result.title]);
    }
}
