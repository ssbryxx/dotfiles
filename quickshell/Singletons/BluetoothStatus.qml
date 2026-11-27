pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    property bool powered: false
    property string deviceName: ""
    property bool watching: false   // le CC le passe à true quand il est ouvert

    function refresh() {
        powerProc.running = false; powerProc.running = true
        nameProc.running = false;  nameProc.running = true
    }

    Process {
        id: powerProc
        command: ["sh", "-c", "bluetoothctl show | grep -q 'Powered: yes' && echo yes || echo no"]
        stdout: StdioCollector { onStreamFinished: root.powered = text.trim() === "yes" }
    }
    Process {
        id: nameProc
        command: ["sh", "-c", "for m in $(bluetoothctl devices Connected | cut -d' ' -f2); do bluetoothctl info $m | grep 'Name:' | cut -d' ' -f2-; break; done"]
        stdout: StdioCollector { onStreamFinished: root.deviceName = text.trim() }
    }
    Timer { interval: 5000; repeat: true; running: root.watching; onTriggered: root.refresh() }
}