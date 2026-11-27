pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import "../"
import "../../Singletons"

PillSurface {
    id: root
    mTop: 16; mLeft: 16; mRight: 16; mBottom: 16

    property string query: ""
    property int selectedIndex: 0
    property var cachedApps: []
    property var usageMap: ({})      // appId → count
    property bool usageLoaded: false

    readonly property string usagePath: Quickshell.env("HOME") + "/.local/share/qs-launcher-usage.json"

    Component.onCompleted: {
        loadUsage()
        buildCache()
    }

    function loadUsage() {
        usageProc.running = false; usageProc.running = true
    }

    function saveUsage() {
        saveProc.command = ["sh", "-c",
            "printf '%s' " + shellEscape(JSON.stringify(root.usageMap)) +
            " > " + JSON.stringify(root.usagePath)]
        saveProc.running = false; saveProc.running = true
    }

    function shellEscape(str) {
        return "'" + str.replace(/'/g, "'\\''") + "'"
    }

    function buildCache() {
        var out = []
        var entries = DesktopEntries.applications
        for (var i = 0; i < entries.values.length; i++) {
            var e = entries.values[i]
            if (!e || e.noDisplay || !e.name) continue
            out.push(e)
        }
        // Tri : usage desc, puis alphabétique
        out.sort(function(a, b) {
            var ua = root.usageMap[a.id || a.name] || 0
            var ub = root.usageMap[b.id || b.name] || 0
            if (ub !== ua) return ub - ua
            return a.name.localeCompare(b.name)
        })
        cachedApps = out
    }

    readonly property var results: {
        var q = query.trim().toLowerCase()
        if (!q.length) return cachedApps.slice(0, 24)
        return cachedApps.filter(function(a) {
            return a.name.toLowerCase().indexOf(q) >= 0
                || (a.comment && a.comment.toLowerCase().indexOf(q) >= 0)
                || (a.executableName && a.executableName.toLowerCase().indexOf(q) >= 0)
        }).slice(0, 24)
    }

    onActiveChanged: {
        if (active) {
            if (cachedApps.length === 0) buildCache()
            query = ""; searchField.text = ""; selectedIndex = 0
            Qt.callLater(function() { searchField.forceActiveFocus() })
        }
    }

    function launch(app) {
        // Incrémente l'usage
        var key = app.id || app.name
        var m = Object.assign({}, root.usageMap)
        m[key] = (m[key] || 0) + 1
        root.usageMap = m
        saveUsage()
        // Re-trie pour la prochaine ouverture
        Qt.callLater(root.buildCache)

        // Lance l'app
        var cmd = ""
        if (app.executableName && app.executableName.length > 0) {
            cmd = app.executableName
        } else if (app.id && app.id.length > 0) {
            cmd = "gtk-launch " + app.id
        } else {
            cmd = app.name.toLowerCase().replace(/\s+/g, "-")
        }

        launchProc.command = ["sh", "-c",
            "setsid -f sh -c " + JSON.stringify(cmd) + " >/dev/null 2>&1 &"]
        launchProc.running = false; launchProc.running = true
        root.requestClose()
    }

    // Charge l'usage depuis le fichier JSON
    Process {
        id: usageProc
        command: ["sh", "-c", "cat " + JSON.stringify(root.usagePath) + " 2>/dev/null || echo '{}'"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.usageMap = JSON.parse(text.trim())
                } catch(e) {
                    root.usageMap = {}
                }
                root.usageLoaded = true
                root.buildCache()
            }
        }
    }

    Process { id: launchProc; command: ["sh", "-c", "true"] }
    Process { id: saveProc;   command: ["sh", "-c", "true"] }

    Column {
        anchors.fill: parent; spacing: 10 * root.s

        Rectangle {
    width: parent.width; height: 42 * root.s
    radius: Motion.rSmall * root.s
    color: "transparent"   // ← fondu, plus de contour ni de fond différent

    Row {
        anchors.fill: parent; anchors.margins: 10 * root.s; spacing: 10 * root.s
        Text { anchors.verticalCenter: parent.verticalCenter; text: "󰍉"; color: Theme.faint; font.pixelSize: 15 * root.s * Theme.fontScale; font.family: Theme.font }
        TextField {
            id: searchField
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 30 * root.s
            background: null; padding: 0; color: Theme.cream
            font.pixelSize: 13 * root.s * Theme.fontScale; font.family: Theme.font
            placeholderText: "Rechercher une app…"; placeholderTextColor: Theme.faint
            selectByMouse: true; selectionColor: Theme.vermLit
            onTextChanged: { root.query = text; root.selectedIndex = 0 }
            Keys.onReturnPressed: { if (root.results.length > 0) root.launch(root.results[root.selectedIndex]) }
            Keys.onUpPressed:   root.selectedIndex = Math.max(0, root.selectedIndex - 1)
            Keys.onDownPressed: root.selectedIndex = Math.min(root.results.length - 1, root.selectedIndex + 1)
            Keys.onEscapePressed: root.requestClose()
        }
    }
}

        Row {
            width: parent.width; spacing: 6 * root.s
            Text { text: root.cachedApps.length + " apps"; color: Theme.faint; font.pixelSize: 9 * root.s; font.family: Theme.font }
            Text {
                visible: query.length === 0
                text: "· utilisées récemment en premier"
                color: Qt.alpha(Theme.faint, 0.5); font.pixelSize: 9 * root.s; font.family: Theme.font; font.italic: true
            }
        }

        ListView {
    id: resultsList
    width: parent.width
    height: parent.height - 52 * root.s
    clip: true; spacing: 2 * root.s
    boundsBehavior: Flickable.StopAtBounds
    model: root.results
    currentIndex: root.selectedIndex
    highlightMoveDuration: 80

    delegate: Rectangle {
        id: row
        required property var modelData
        required property int index
        width: resultsList.width; height: 44 * root.s
        radius: 10 * root.s
        color: index === root.selectedIndex ? Qt.alpha(Theme.onGlow, 0.16) : (rH.hovered ? Theme.frameBg : "transparent")
        border.width: index === root.selectedIndex ? 1 : 0
        border.color: Qt.alpha(Theme.onGlow, 0.4)
        Behavior on color { ColorAnimation { duration: Motion.fast } }

        Row {
            anchors.fill: parent; anchors.margins: 8 * root.s; spacing: 10 * root.s

            Item {
                anchors.verticalCenter: parent.verticalCenter
                width: 26 * root.s; height: 26 * root.s

                Image {
                    id: aI; anchors.fill: parent
                    source: row.modelData.icon ? ("image://icon/" + row.modelData.icon) : ""
                    fillMode: Image.PreserveAspectFit; smooth: true; asynchronous: true
                    visible: status === Image.Ready && source !== ""
                }
                Rectangle {
                    visible: !aI.visible; anchors.fill: parent; radius: 6 * root.s
                    color: Qt.alpha(Theme.onGlow, 0.12)
                    Text {
                        anchors.centerIn: parent
                        text: row.modelData.name ? row.modelData.name[0].toUpperCase() : "?"
                        color: Theme.onGlow; font.pixelSize: 12 * root.s; font.family: Theme.font; font.weight: Font.Bold
                    }
                }
            }

            Column {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - 40 * root.s; spacing: 1 * root.s

                Text {
                    text: row.modelData.name || ""
                    color: index === root.selectedIndex ? Theme.cream : Theme.subtle
                    font.pixelSize: 12 * root.s; font.family: Theme.font; font.weight: Font.Medium
                    elide: Text.ElideRight; width: parent.width
                }
                Text {
                    visible: row.modelData.comment && row.modelData.comment.length > 0
                    text: row.modelData.comment || ""
                    color: Theme.faint; font.pixelSize: 9 * root.s; font.family: Theme.font
                    elide: Text.ElideRight; width: parent.width
                }
            }
        }

        HoverHandler { id: rH; onHoveredChanged: if (hovered) root.selectedIndex = row.index }
        TapHandler { onTapped: root.launch(row.modelData) }
    }
}
    }

    Connections {
        target: DesktopEntries.applications
        function onValuesChanged() { root.buildCache() }
    }
}