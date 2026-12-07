import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components

Column {
    id: root

    readonly property var drawLabels: ({ Charging: "Charging", Discharging: "Drawing" })
    readonly property bool limited: Hardware.chargeLimit >= 0

    visible: Hardware.hasCell
    spacing: Theme.spacing + 4

    SectionTag {
        width: parent.width
        text: "Battery health"
        detail: Hardware.designCapacity > 0
            ? `${Hardware.fullCapacity.toFixed(1)} of ${Hardware.designCapacity.toFixed(1)} ${Hardware.capacityUnit}`
            : ""
    }

    RowLayout {
        width: parent.width
        spacing: 6
        uniformCellSizes: true

        FactTile {
            visible: Hardware.healthPercent >= 0
            label: "Health"
            value: Hardware.healthPercent
            unit: "%"
            tone: Hardware.healthPercent < 60 ? "error" : Hardware.healthPercent < 80 ? "warning" : ""
        }

        FactTile {
            visible: Hardware.cycles > 0
            label: "Cycles"
            value: Hardware.cycles
        }

        FactTile {
            label: root.drawLabels[Hardware.cell.status] ?? "Resting"
            value: Hardware.drawWatts.toFixed(1)
            unit: "W"
        }

        FactTile {
            visible: root.limited && !Hardware.chargeLimitWritable
            label: "Limit"
            value: Hardware.chargeLimit
            unit: "%"
        }
    }

    SectionTag {
        visible: Hardware.chargeLimitWritable
        width: parent.width
        text: "Charge limit"
        detail: Hardware.chargeLimit >= 100 ? "Charges fully" : `Stops at ${Hardware.chargeLimit}%`
    }

    Segmented {
        visible: Hardware.chargeLimitWritable
        width: parent.width
        options: Hardware.chargeLimitChoices.map(percent => ({ key: String(percent), label: `${percent}%` }))
        currentKey: String(Hardware.chargeLimit)
        onSelected: key => Hardware.setChargeLimit(Number(key))
    }
}
