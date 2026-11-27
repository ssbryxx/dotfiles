pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property bool active: false

    function enable() {
        active = true
        // Désactive animations, blur, shadow dans Hyprland
        gamingProc.command = ["sh", "-c",
            "hyprctl keyword animations:enabled false && " +
            "hyprctl keyword decoration:blur:enabled false && " +
            "hyprctl keyword decoration:shadow:enabled false && " +
            "hyprctl keyword general:gaps_in 2 && " +
            "hyprctl keyword general:gaps_out 4 && " +
            "hyprctl keyword decoration:rounding 4 && " +
            // Performance CPU
            "echo performance | sudo tee /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor > /dev/null 2>&1 || true"
        ]
        gamingProc.running = false; gamingProc.running = true
    }

    function disable() {
        active = false
        // Restaure la config normale
        restoreProc.command = ["sh", "-c", "hyprctl reload"]
        restoreProc.running = false; restoreProc.running = true
    }

    Process { id: gamingProc;   command: ["sh", "-c", "true"] }
    Process { id: restoreProc;  command: ["hyprctl", "reload"] }
}