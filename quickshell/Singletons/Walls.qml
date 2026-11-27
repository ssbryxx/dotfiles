pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

Singleton {
    id: root
    property var entries: []
    property string current: ""
    property bool pending: false
    property string queued: ""
    readonly property string wpDir: Quickshell.env("HOME") + "/Images/Wallpapers"

    function refresh() { if (listProc.running) { pending = true; return } listProc.running = true }

    // awww fait d'abord son fondu (invisible sous un fond animé), puis on retire mpvpaper
    function imageCmd(path) {
        return ["sh", "-c",
            "awww img \"$1\" --transition-type fade --transition-duration 0.4 --transition-fps 60; sleep 0.45; pkill -x mpvpaper; true",
            "_", path]
    }
    function apply(path) {
        if (!path || path.length === 0) return
        if (applyProc.running) { queued = path; return }
        applyProc.command = imageCmd(path); applyProc.running = true; current = path
    }

    // Fond animé : fondu awww vers sa première image, puis mpvpaper prend le relais
    function applyVideo(path) {
        var mon = Hyprland.focusedMonitor ? Hyprland.focusedMonitor.name : ""
        if (!path || path.length === 0 || mon.length === 0) return
        current = path
        Quickshell.execDetached(["sh", "-c",
            "pkill -x mpvpaper; f=/tmp/qs-vidframe.png; " +
            "ffmpeg -y -loglevel error -i \"$2\" -frames:v 1 \"$f\" && " +
            "awww img \"$f\" --transition-type fade --transition-duration 0.4 --transition-fps 60; " +
            "sleep 0.5; exec mpvpaper -o 'no-audio loop' \"$1\" \"$2\"",
            "_", mon, path])
    }

    Process {
        id: listProc
        command: ["sh", "-c",
            "find \"$1\" -maxdepth 2 -type f \\( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \\) | sort",
            "_", root.wpDir]
        stdout: StdioCollector {
            onStreamFinished: {
                var out = []
                var lines = text.split("\n")
                for (var i = 0; i < lines.length; i++) {
                    var p = lines[i].trim()
                    if (p.length) out.push({ path: p, name: p.substring(p.lastIndexOf("/") + 1) })
                }
                root.entries = out
                if (root.pending) { root.pending = false; Qt.callLater(root.refresh) }
            }
        }
    }
    Process {
        id: applyProc
        command: ["true"]
        onExited: {
            if (root.queued.length) {
                var n = root.queued; root.queued = ""
                applyProc.command = root.imageCmd(n); applyProc.running = true; root.current = n
            }
        }
    }
    Component.onCompleted: refresh()
}