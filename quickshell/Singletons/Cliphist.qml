pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    property var entries: []
    property string query: ""

    readonly property var filtered: {
        var q = query.trim().toLowerCase()
        if (!q.length) return entries
        return entries.filter(function(e) {
            return e.preview.toLowerCase().indexOf(q) >= 0
        })
    }

    function refresh() {
        listProc.running = false
        listProc.running = true
    }

    function copy(entry) {
        // cliphist decode lit depuis stdin via le pipe
        copyProc.command = ["sh", "-c",
            "printf '%s' " + shellEscape(entry.raw) + " | cliphist decode | wl-copy"]
        copyProc.running = false
        copyProc.running = true
    }

    function remove(entry) {
        removeProc.command = ["sh", "-c",
            "printf '%s' " + shellEscape(entry.raw) + " | cliphist delete"]
        removeProc.running = false
        removeProc.running = true
        entries = entries.filter(function(e) { return e.id !== entry.id })
    }

    function wipe() {
        wipeProc.running = false; wipeProc.running = true
        entries = []
    }

    // Échappe une chaîne pour sh -c 'printf ...'
    function shellEscape(str) {
        return "'" + str.replace(/'/g, "'\\''") + "'"
    }

    Process {
        id: listProc
        command: ["cliphist", "list"]
        stdout: StdioCollector {
            onStreamFinished: {
                var lines = text.split("\n")
                var out = []
                for (var i = 0; i < lines.length; i++) {
                    var l = lines[i]
                    if (!l.trim().length) continue
                    var tab = l.indexOf("\t")
                    var id = tab >= 0 ? l.substring(0, tab) : String(i)
                    var preview = tab >= 0 ? l.substring(tab + 1) : l
                    preview = preview.trim()
                    if (preview.length > 100) preview = preview.substring(0, 100) + "…"
                    out.push({ id: id, preview: preview, raw: l })
                }
                root.entries = out
            }
        }
    }

    Process { id: copyProc;   command: ["sh", "-c", "true"] }
    Process { id: removeProc; command: ["sh", "-c", "true"] }
    Process { id: wipeProc;   command: ["cliphist", "wipe"] }

    Component.onCompleted: refresh()
}