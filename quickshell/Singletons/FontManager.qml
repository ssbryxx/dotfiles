pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    property var map: ({})
    readonly property string path: Quickshell.env("HOME") + "/.config/themes/fonts.json"

    function fontFor(themeId) { return map[themeId] || "" }
    function applyForTheme(themeId) { Flags.uiFont = map[themeId] || "" }

    function setFont(themeId, family) {
        var m = Object.assign({}, map)
        m[themeId] = family
        map = m
        writer.setText(JSON.stringify(m, null, 2))
        if (themeId === Theme.active) Flags.uiFont = family
    }

    FileView { id: reader; path: root.path; blockLoading: true; printErrors: false }
    FileView { id: writer; path: root.path; atomicWrites: true; printErrors: false }

    // Changer de thème change aussi la police
    Connections {
        target: Theme
        function onActiveChanged() { root.applyForTheme(Theme.active) }
    }

    Component.onCompleted: {
        try {
            var t = reader.text()
            if (t && t.trim().length > 0) root.map = JSON.parse(t)
        } catch (e) { root.map = ({}) }
        root.applyForTheme(Theme.active)
    }
}