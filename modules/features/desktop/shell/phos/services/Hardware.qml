pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property int watchers: 0
    property var cell: ({})
    property var sensors: []

    readonly property string supplyRoot: "/sys/class/power_supply"
    readonly property string sensorRoot: "/sys/class/hwmon"
    readonly property string embeddedController: "cros_ec"
    readonly property var chipLabels: ({ k10temp: "CPU", coretemp: "CPU", amdgpu: "GPU", nvme: "SSD", [embeddedController]: "Board" })
    readonly property var chargeLimitChoices: [60, 70, 80, 90, 100]
    readonly property string snapshotScript: `
        exec 2> /dev/null
        for cell in "$1"/BAT*; do
            [ -d "$cell" ] || continue
            echo "cell path $cell"
            for fact in energy_full energy_full_design charge_full charge_full_design cycle_count power_now current_now voltage_now status charge_control_end_threshold; do
                [ -r "$cell/$fact" ] && read -r value < "$cell/$fact" && echo "cell $fact $value"
            done
            [ -w "$cell/charge_control_end_threshold" ] && echo "cell limit_writable yes"
            break
        done
        for chip in "$2"/hwmon*; do
            [ -r "$chip/name" ] && read -r name < "$chip/name" || continue
            for input in "$chip"/fan*_input "$chip"/temp*_input; do
                [ -r "$input" ] && read -r value < "$input" || continue
                label=
                [ -r "\${input%_input}_label" ] && read -r label < "\${input%_input}_label"
                channel=\${input##*/}
                echo "sensor $name \${channel%_input} $value $label"
            done
        done`

    readonly property string limitScript: `
        for limit in "$2"/BAT*/charge_control_end_threshold; do
            [ -w "$limit" ] && echo "$1" > "$limit"
        done`

    readonly property bool hasCell: cell.path !== undefined
    readonly property bool measuresEnergy: cell.energy_full !== undefined
    readonly property string capacityUnit: measuresEnergy ? "Wh" : "Ah"
    readonly property real fullCapacity: Number(cell.energy_full ?? cell.charge_full ?? 0) / 1e6
    readonly property real designCapacity: Number(cell.energy_full_design ?? cell.charge_full_design ?? 0) / 1e6
    readonly property int healthPercent: designCapacity > 0 ? Math.round(fullCapacity / designCapacity * 100) : -1
    readonly property int cycles: Number(cell.cycle_count ?? 0)
    readonly property real drawWatts: cell.power_now !== undefined
        ? Number(cell.power_now) / 1e6
        : Math.abs(Number(cell.current_now ?? 0)) * Number(cell.voltage_now ?? 0) / 1e12
    readonly property int chargeLimit: Number(cell.charge_control_end_threshold ?? -1)
    readonly property bool chargeLimitWritable: cell.limit_writable === "yes"

    readonly property var fans: {
        const spinners = sensors.filter(sensor => sensor.channel.startsWith("fan"));
        const chip = (spinners.find(sensor => sensor.chip === embeddedController) ?? spinners[0])?.chip;
        return spinners
            .filter(sensor => sensor.chip === chip)
            .map((sensor, index) => ({ label: sensor.label || `Fan ${index + 1}`, revolutions: sensor.value }));
    }
    readonly property var temperatures: {
        const hottest = {};
        for (const sensor of sensors) {
            const label = chipLabels[sensor.chip];
            if (label !== undefined && sensor.channel.startsWith("temp"))
                hottest[label] = Math.max(hottest[label] ?? 0, Math.round(sensor.value / 1000));
        }
        return Object.keys(hottest).map(label => ({ label: label, celsius: hottest[label] }));
    }

    function receive(text: string): void {
        const facts = {};
        const readings = [];
        for (const line of text.split("\n")) {
            const fields = line.trim().split(" ");
            if (fields[0] === "cell")
                facts[fields[1]] = fields.slice(2).join(" ");
            else if (fields[0] === "sensor")
                readings.push({ chip: fields[1], channel: fields[2], value: Number(fields[3]), label: fields.slice(4).join(" ") });
        }
        cell = facts;
        sensors = readings;
    }

    function refresh(): void {
        reader.running = true;
    }

    function setChargeLimit(percent: int): void {
        writer.createObject(root, { command: ["sh", "-c", limitScript, "sh", String(Math.max(20, Math.min(100, percent))), supplyRoot] });
    }

    Timer {
        interval: 3000
        running: root.watchers > 0
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }

    Process {
        id: reader
        command: ["sh", "-c", root.snapshotScript, "sh", root.supplyRoot, root.sensorRoot]
        stdout: StdioCollector {
            onStreamFinished: root.receive(text)
        }
    }

    Component {
        id: writer

        Command {
            done: () => root.refresh()
        }
    }
}
