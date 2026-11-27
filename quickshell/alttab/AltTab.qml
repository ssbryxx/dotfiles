pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Hyprland
import "../Singletons"

Item {
    id: root
    property real s: 1
    property bool open: false
    property int selectedIndex: 0
    signal close()

    // Groupe les fenêtres par workspace
    readonly property var workspaces: {
        var wss = {}
        var order = []
        var clients = Hyprland.toplevels.values
        for (var i = 0; i < clients.length; i++) {
            var c = clients[i]
            if (!c || !c.appId) continue
            var wsName = c.workspace ? (c.workspace.name || "?") : "?"
            var wsId   = c.workspace ? (c.workspace.id   || 0)  : 0
            if (!wss[wsId]) {
                wss[wsId] = { id: wsId, name: wsName, clients: [] }
                order.push(wsId)
            }
            wss[wsId].clients.push(c)
        }
        order.sort(function(a,b) { return a - b })
        return order.map(function(id) { return wss[id] })
    }

    // Liste plate pour navigation
    readonly property var flatClients: {
        var out = []
        for (var i = 0; i < workspaces.length; i++)
            for (var j = 0; j < workspaces[i].clients.length; j++)
                out.push(workspaces[i].clients[j])
        return out
    }

    function next() {
        if (flatClients.length === 0) return
        selectedIndex = (selectedIndex + 1) % flatClients.length
    }

    function prev() {
        if (flatClients.length === 0) return
        selectedIndex = (selectedIndex - 1 + flatClients.length) % flatClients.length
    }

    function activate() {
        if (flatClients.length === 0) { root.close(); return }
        var idx = Math.min(selectedIndex, flatClients.length - 1)
        var c = flatClients[idx]
        if (c && c.address) {
            Hyprland.dispatch("focuswindow address:" + c.address)
        }
        root.close()
    }

    onOpenChanged: {
        if (open) {
            selectedIndex = 0
            // Focus la première fenêtre non-active si possible
            var focused = Hyprland.focusedClient
            if (focused) {
                for (var i = 0; i < flatClients.length; i++) {
                    if (flatClients[i].address !== focused.address) {
                        selectedIndex = i; break
                    }
                }
            }
        }
    }

    anchors.centerIn: parent
    width: Math.min(parent.width - 80 * s, 900 * s)
    implicitHeight: contentCol.implicitHeight + 32 * s
    visible: open
    opacity: open ? 1 : 0
    Behavior on opacity { NumberAnimation { duration: Motion.fast } }

    Rectangle {
        anchors.fill: parent; radius: 20 * root.s
        border.width: 1; border.color: Theme.border
        gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.alpha(Theme.cardTop, 0.97) }
            GradientStop { position: 1.0; color: Qt.alpha(Theme.cardBot, 0.97) }
        }
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true; shadowColor: Qt.rgba(0,0,0,0.55)
            shadowBlur: 0.9; shadowVerticalOffset: 10 * root.s
        }
        Rectangle {
            anchors.top: parent.top; anchors.left: parent.left; anchors.right: parent.right
            anchors.topMargin: 1; anchors.leftMargin: 20*root.s; anchors.rightMargin: 20*root.s
            height: 1; color: Theme.sheen
        }
    }

    Column {
        id: contentCol
        anchors.left: parent.left; anchors.right: parent.right
        anchors.top: parent.top; anchors.margins: 16 * root.s
        spacing: 12 * root.s

        // Par workspace
        Repeater {
            model: root.workspaces

            Column {
                id: wsSection
                required property var modelData
                required property int index
                width: parent.width; spacing: 6 * root.s

                // Label workspace
                Text {
                    text: "Workspace " + wsSection.modelData.name
                    color: Theme.faint; font.pixelSize: 9 * root.s; font.family: Theme.font
                    font.weight: Font.Bold; font.capitalization: Font.AllUppercase
                    font.letterSpacing: 1.2 * root.s
                }

                // Fenêtres du workspace
                Row {
                    width: parent.width; spacing: 8 * root.s

                    Repeater {
                        model: wsSection.modelData.clients

                        Item {
                            id: winItem
                            required property var modelData
                            required property int index

                            // Index global pour la sélection
                            readonly property int globalIndex: {
                                var idx = 0
                                for (var i = 0; i < wsSection.index; i++)
                                    idx += root.workspaces[i].clients.length
                                return idx + winItem.index
                            }

                            readonly property bool isSelected: globalIndex === root.selectedIndex

                            width: 100 * root.s; height: 84 * root.s

                            Rectangle {
                                anchors.fill: parent; radius: 12 * root.s
                                color: winItem.isSelected
                                    ? Qt.alpha(Theme.onGlow, 0.18)
                                    : (wH.hovered ? Theme.frameBg : "transparent")
                                border.width: winItem.isSelected ? 1 : 0
                                border.color: Qt.alpha(Theme.onGlow, 0.5)
                                Behavior on color { ColorAnimation { duration: Motion.fast } }
                            }

                            Column {
                                anchors.centerIn: parent; spacing: 6 * root.s

                                Item {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    width: 40 * root.s; height: 40 * root.s

                                    Image {
                                        id: wIcon; anchors.fill: parent
                                        source: winItem.modelData.appId
                                            ? Quickshell.iconPath(winItem.modelData.appId, true) : ""
                                        fillMode: Image.PreserveAspectFit
                                        smooth: true; asynchronous: true
                                        visible: status === Image.Ready && source.length > 0
                                    }
                                    Rectangle {
                                        visible: !wIcon.visible; anchors.fill: parent; radius: 8 * root.s
                                        color: Qt.alpha(Theme.onGlow, 0.12)
                                        border.width: 1; border.color: Qt.alpha(Theme.onGlow, 0.3)
                                        Text {
                                            anchors.centerIn: parent
                                            text: winItem.modelData.appId
                                                ? winItem.modelData.appId[0].toUpperCase() : "?"
                                            color: Theme.onGlow
                                            font.pixelSize: 18 * root.s; font.family: Theme.font; font.weight: Font.Bold
                                        }
                                    }
                                }

                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: winItem.modelData.appId || ""
                                    color: winItem.isSelected ? Theme.cream : Theme.dim
                                    font.pixelSize: 9 * root.s; font.family: Theme.font
                                    font.weight: winItem.isSelected ? Font.Bold : Font.Normal
                                    elide: Text.ElideRight
                                    width: 88 * root.s; horizontalAlignment: Text.AlignHCenter
                                }
                            }

                            HoverHandler { id: wH; onHoveredChanged: if (hovered) root.selectedIndex = winItem.globalIndex }
                            TapHandler {
                                onTapped: {
                                    root.selectedIndex = winItem.globalIndex
                                    root.activate()
                                }
                            }
                        }
                    }
                }
            }
        }

        // Hint navigation
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "Tab · ⇥ suivant   Shift+Tab · ⇤ précédent   Enter · ouvrir   Esc · annuler"
            color: Theme.faint; font.pixelSize: 9 * root.s; font.family: Theme.font
        }
    }
}