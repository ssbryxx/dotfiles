pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    readonly property string path: Quickshell.env("HOME") + "/.config/themes/glass"
    property bool enabled: false

    function set(v) { enabled = v; writer.setText(v ? "1" : "0") }
    function toggle() { set(!enabled) }

    FileView { id: reader; path: root.path; blockLoading: true; printErrors: false }
    FileView { id: writer; path: root.path; atomicWrites: true; printErrors: false }

    Component.onCompleted: { try { root.enabled = (reader.text() || "").trim() === "1" } catch (e) {} }
}