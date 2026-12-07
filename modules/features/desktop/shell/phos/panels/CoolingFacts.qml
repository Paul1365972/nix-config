pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.components

Column {
    id: root

    readonly property int spinning: Hardware.fans.filter(fan => fan.revolutions > 0).length

    visible: Hardware.fans.length + Hardware.temperatures.length > 0
    spacing: Theme.spacing + 4

    SectionTag {
        width: parent.width
        text: "Cooling"
        detail: Hardware.fans.length === 0 ? "" : root.spinning === 0 ? "Fans at rest" : `${root.spinning} of ${Hardware.fans.length} fans spinning`
    }

    GridLayout {
        width: parent.width
        columns: 4
        columnSpacing: 6
        rowSpacing: 6
        uniformCellWidths: true

        Repeater {
            model: Hardware.temperatures.length

            FactTile {
                required property int index
                readonly property var reading: Hardware.temperatures[index] ?? ({ label: "", celsius: 0 })

                label: reading.label
                value: reading.celsius
                unit: "°C"
                tone: reading.celsius >= 95 ? "error" : reading.celsius >= 80 ? "warning" : ""
            }
        }

        Repeater {
            model: Hardware.fans.length

            FactTile {
                required property int index
                readonly property var fan: Hardware.fans[index] ?? ({ label: "", revolutions: 0 })

                label: fan.label
                value: fan.revolutions
                unit: "rpm"
            }
        }
    }
}
