import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    IpcHandler {
        target: "hardware"

        function chargeLimit(percent: int): void {
            Hardware.setChargeLimit(percent);
        }
    }

    IpcHandler {
        target: "firmware"

        function check(): void {
            Firmware.check();
        }

        function install(): void {
            Firmware.install();
        }
    }

    IpcHandler {
        target: "inputMode"

        function toggle(): void {
            InputMode.toggle();
        }
    }
}
