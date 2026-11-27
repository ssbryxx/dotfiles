pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

Singleton {
    id: root
    property string path: ""
    readonly property bool available: path.length > 0
    property bool enabled: false          // toujours éteint au démarrage
    property double lastPush: 0

    // 1) ~/.config/themes/crt-path (ton choix), 2) un fichier shader dont le nom contient "crt"
    Process {
        id: finder
        command: ["sh", "-c",
            "f=\"$HOME/.config/themes/crt-path\"; " +
            "if [ -s \"$f\" ]; then head -1 \"$f\"; exit; fi; " +
            "find \"$HOME/.config\" \"$HOME/.local/share\" /usr/share/hypr /usr/share/hyprland -type f " +
            "\\( -iname '*.frag' -o -iname '*.glsl' \\) 2>/dev/null | { grep -i crt || true; } | head -1"]
        stdout: StdioCollector { onStreamFinished: root.path = text.trim() }
    }

    function esc(p) { return p.replace(/["\\]/g, "\\$&") }

    function push() {
        lastPush = Date.now()
        var p = (enabled && available) ? esc(path) : ""
        Quickshell.execDetached(["hyprctl", "eval",
            "hl.config({ decoration = { screen_shader = \"" + p + "\" } })"])
    }
    function apply(on) { enabled = on && available; push() }
    function toggle() { apply(!enabled) }
    function reapply() { push() }

    // Chaque reload (thème, fin du mode gaming, sauvegarde d'un fichier) réimpose ton choix
    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (event.name === "configreloaded" && Date.now() - root.lastPush > 800) settle.restart()
        }
    }
    Timer { id: settle; interval: 250; onTriggered: root.push() }

    Component.onCompleted: finder.running = true
}