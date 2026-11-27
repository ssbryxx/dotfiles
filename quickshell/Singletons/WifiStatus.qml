pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property bool connected: false
    property string ssid: ""
    property int signalPct: 0
    property bool wifiEnabled: true

    function refresh() {
        statusProc.running = false
        statusProc.running = true
    }

    Process {
        id: statusProc
        command: ["sh", "-c", "nmcli -t -f active,ssid,signal dev wifi 2>/dev/null | grep '^yes'"]
        stdout: StdioCollector {
            onStreamFinished: {
                var line = text.trim()
                if (line.length === 0) {
                    root.connected = false
                    root.ssid = ""
                    root.signalPct = 0
                    return
                }
                var parts = line.split(":")
                root.connected = true
                root.ssid = parts[1] || ""
                root.signalPct = parseInt(parts[2]) || 0
            }
        }
    }

    Process {
        id: radioProc
        command: ["sh", "-c", "nmcli radio wifi"]
        stdout: StdioCollector {
            onStreamFinished: root.wifiEnabled = text.trim() === "enabled"
        }
    }

    Timer { interval: 4000; running: true; repeat: true; onTriggered: { statusProc.running = false; statusProc.running = true } }
    Component.onCompleted: { refresh(); radioProc.running = true }
}