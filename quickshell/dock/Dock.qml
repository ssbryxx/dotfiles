pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import "../Singletons"

Item {
    id: dock
    property real s: 1
    property string screenName: ""

    readonly property bool anyFullscreen: {
        var mons = Hyprland.monitors.values
        for (var i = 0; i < mons.length; i++) {
            if (mons[i].name !== screenName) continue
            var ws = mons[i].activeWorkspace
            var o = ws ? ws.lastIpcObject : null
            return o ? !!o.hasfullscreen : false
        }
        return false
    }

    readonly property bool hasWindows: {
        var mons = Hyprland.monitors.values
        for (var i = 0; i < mons.length; i++) {
            if (mons[i].name !== screenName) continue
            var ws = mons[i].activeWorkspace
            if (!ws) return false
            var clients = Hyprland.toplevels.values
            for (var j = 0; j < clients.length; j++) {
                var c = clients[j]
                if (c && c.workspace && c.workspace.id === ws.id) return true
            }
            return false
        }
        return false
    }

    // Visible si workspace vide ET pas fullscreen
    readonly property bool dockForceVisible: !anyFullscreen && !hasWindows

    readonly property var openClients: {
        var clients = Hyprland.toplevels.values
        var seen = ({}); var out = []
        for (var i = 0; i < clients.length; i++) {
            var c = clients[i]
            if (c && c.appId && !seen[c.appId]) {
                seen[c.appId] = true
                out.push({ appId: c.appId, title: c.title || c.appId, address: c.address || "" })
            }
        }
        return out
    }

    property var pinnedApps: [
        { name: "Brave",    icon: "brave",   cmd: "brave"   },
        { name: "Kitty",    icon: "kitty",   cmd: "kitty"   },
        { name: "Thunar",   icon: "thunar",  cmd: "thunar"  },
        { name: "VSCode",   icon: "code",    cmd: "code"    },
        { name: "Spotify",  icon: "spotify", cmd: "spotify" },
        { name: "Discord",  icon: "discord", cmd: "discord" }
    ]

    implicitWidth:  row.implicitWidth + 24 * s
    implicitHeight: 54 * s

    Rectangle {
        id: dockBg; anchors.fill: parent; radius: 16 * dock.s
        border.width: 1; border.color: Theme.border
        gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.alpha(Theme.cardTop, 0.94) }
            GradientStop { position: 1.0; color: Qt.alpha(Theme.cardBot, 0.94) }
        }
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true; shadowColor: Qt.rgba(0,0,0,0.4)
            shadowBlur: 0.8; shadowVerticalOffset: 4 * dock.s
        }
        Rectangle {
            anchors.top: parent.top; anchors.left: parent.left; anchors.right: parent.right
            anchors.topMargin: 1; anchors.leftMargin: dockBg.radius*0.5; anchors.rightMargin: dockBg.radius*0.5
            height: 1; color: Theme.sheen
        }
    }

    Row {
        id: row; anchors.centerIn: parent; spacing: 4 * dock.s

        Repeater {
            model: dock.pinnedApps
            delegate: DockItem {
                required property var modelData
                s: dock.s; iconName: modelData.icon; appName: modelData.name
                isOpen: {
                    var cl = dock.openClients
                    for (var i = 0; i < cl.length; i++)
                        if (cl[i].appId.toLowerCase().indexOf(modelData.icon.toLowerCase()) >= 0)
                            return true
                    return false
                }
                onClicked: {
                    var cl = Hyprland.toplevels.values
                    for (var i = 0; i < cl.length; i++) {
                        if (cl[i] && cl[i].appId && cl[i].appId.toLowerCase().indexOf(modelData.icon.toLowerCase()) >= 0) {
                            Hyprland.dispatch("focuswindow address:" + cl[i].address)
                            return
                        }
                    }
                    lProc.command = ["sh", "-c", modelData.cmd + " &"]
                    lProc.running = false; lProc.running = true
                }
            }
        }

        Rectangle {
            visible: extraRep.count > 0
            anchors.verticalCenter: parent.verticalCenter
            width: 1; height: 28 * dock.s; color: Theme.hair
        }

        Repeater {
            id: extraRep
            model: {
                var pinned = dock.pinnedApps.map(function(p) { return p.icon.toLowerCase() })
                return dock.openClients.filter(function(c) {
                    return !pinned.some(function(p) { return c.appId.toLowerCase().indexOf(p) >= 0 })
                })
            }
            delegate: DockItem {
                required property var modelData
                s: dock.s; iconName: modelData.appId; appName: modelData.appId; isOpen: true
                onClicked: {
                    var cl = Hyprland.toplevels.values
                    for (var i = 0; i < cl.length; i++)
                        if (cl[i] && cl[i].appId === modelData.appId) {
                            Hyprland.dispatch("focuswindow address:" + cl[i].address)
                            return
                        }
                }
            }
        }
    }

    Process { id: lProc; command: ["sh", "-c", "kitty &"] }
}