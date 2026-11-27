pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    property real value: 0.7
    property bool present: false
    property real pending: -1

    function refresh() { readProc.running = false; readProc.running = true }

    function set(v) {
        value = Math.max(0.01, Math.min(1, v))
        pending = value
        if (!throttle.running) throttle.start()
    }

    Timer {
        id: throttle; interval: 60
        onTriggered: {
            if (root.pending >= 0) {
                Quickshell.execDetached(["brightnessctl", "set", Math.round(root.pending * 100) + "%"])
                root.pending = -1
            }
        }
    }
    Process {
        id: readProc
        command: ["brightnessctl", "-m"]
        stdout: StdioCollector {
            onStreamFinished: {
                var f = text.trim().split(",")
                if (f.length >= 4) { root.present = true; root.value = (parseInt(f[3]) || 0) / 100 }
            }
        }
    }
    Component.onCompleted: refresh()
}