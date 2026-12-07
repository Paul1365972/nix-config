import QtQuick
import Quickshell
import Quickshell.Io

LauncherProvider {
    id: root

    property string calculation: ""
    property string calculated: ""
    readonly property string expression: asked ? term : ""

    results: calculation !== "" && calculated === expression ? [{ title: calculation, detail: "Enter copies the result", icon: "calculate" }] : []

    onExpressionChanged: {
        if (expression === "")
            calculation = "";
        else if (!calculator.running)
            calculator.start(expression);
    }

    function activate(result: var, alternate: bool): void {
        Quickshell.execDetached(["wl-copy", "--", result.title]);
    }

    Process {
        id: calculator

        property string expression

        function start(text: string): void {
            expression = text;
            command = ["qalc", "--terse", "--", text];
            running = true;
        }

        stdout: StdioCollector {
            onStreamFinished: {
                root.calculation = text.trim();
                root.calculated = calculator.expression;
            }
        }
        onExited: {
            if (root.expression !== "" && root.expression !== expression)
                start(root.expression);
        }
    }
}
