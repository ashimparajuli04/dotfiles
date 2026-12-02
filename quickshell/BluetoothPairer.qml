pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Io

// Quickshell has no BlueZ pairing agent, so pairing is delegated to
// bluetoothctl (which registers one). Two things matter for a durable bond:
//
//  · The adapter must be *bondable* while pairing. When it isn't, the kernel
//    forces the "No Bonding" auth requirement and BlueZ discards the link key
//    ("Store hint: No"). The device then pairs for a second, disconnects and
//    is unpaired again.
//  · The process must outlive the DeviceRow. A device reports Connected before
//    pairing finishes, so it leaves the NEARBY list and its delegate (and any
//    Process owned by it) is destroyed mid-pair.
//
// This singleton keeps the process alive for the whole operation, sets
// Pairable synchronously before Pair(), and restores the previous Pairable
// state afterwards.
QtObject {
    id: pairer

    // Device currently being paired ("" while idle). BluetoothPanel uses this
    // to keep the row in NEARBY with a "Pairing…" label instead of letting it
    // jump to CONNECTED halfway through.
    property string address: ""
    readonly property bool busy: pairProc.running

    // Last failure, kept after address is cleared so the row can show it when
    // the device drops back into NEARBY.
    property string errorAddress: ""
    property string error: ""

    property var pairAdapter: null
    property bool wasPairable: false

    function pair(device) {
        if (!device || pairer.busy)
            return

        pairer.address = device.address
        pairer.error = ""
        pairer.errorAddress = ""
        pairer.pairAdapter = device.adapter
        pairer.wasPairable = pairer.pairAdapter ? pairer.pairAdapter.pairable : false

        // Also set it from QML; the shell below sets it synchronously before
        // Pair() so there is no race with the D-Bus property write.
        if (pairer.pairAdapter)
            pairer.pairAdapter.pairable = true

        pairProc.command = [
            "sh", "-c",
            "bluetoothctl pairable on >/dev/null 2>&1; " +
            "timeout 45 bluetoothctl pair \"$1\" >/dev/null 2>&1; " +
            "if bluetoothctl info \"$1\" 2>/dev/null | grep -q 'Paired: yes'; then " +
            "  bluetoothctl trust \"$1\" >/dev/null 2>&1; " +
            "  bluetoothctl connect \"$1\" >/dev/null 2>&1; " +
            "  exit 0; " +
            "fi; exit 1",
            "bt-pair", pairer.address
        ]
        pairProc.running = true
    }

    property Process pairProc: Process {
        running: false

        onExited: function (exitCode) {
            if (pairer.pairAdapter)
                pairer.pairAdapter.pairable = pairer.wasPairable
            pairer.pairAdapter = null

            if (exitCode !== 0) {
                pairer.error = "Pairing failed — put the device in pairing mode and try again"
                pairer.errorAddress = pairer.address
            }
            pairer.address = ""
        }
    }
}
