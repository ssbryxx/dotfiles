pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "../Singletons"

PanelWindow {
    id: root

    property bool open: false
    property string query: ""
    property int selectedIndex: 0
    property var cachedApps: []

    // Centré à l'écran, ne réserve pas d'espace
    anchors.top: true; anchors.left: true; anchors.right: true; anchors.bottom: true
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    WlrLayershell.namespace: "launcher"
    color: "transparent"
    visible: open

    mask: open ? fullRegion : emptyRegion
    Region { id: emptyRegion }
    Region { id: fullRegion; width: root.width; height: root.height }

    // Backdrop
    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(0, 0, 0, 0.45)
        opacity: root.open ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Motion.fast } }

        // Clic en dehors ferme
        MouseArea {
            anchors.fill: parent
            onClicked: root.close()
        }
    }

    // Fenêtre principale
    Rectangle {
        id: win
        anchors.top: parent.top
        anchors.topMargin: parent.height * 0.12
        anchors.horizontalCenter: parent.horizontalCenter
        width: 580 * scl; height: 480 * scl

        readonly property real scl: root.height / 1080

        radius: 20 * scl
        color: Theme.cardTop
        border.width: 1; border.color: Theme.border

        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: Qt.rgba(0, 0, 0, 0.6)
            shadowBlur: 1.0
            shadowVerticalOffset: 12 * win.scl
        }

        // Sheen
        Rectangle {
            anchors.top: parent.top; anchors.left: parent.left; anchors.right: parent.right
            anchors.topMargin: 1
            anchors.leftMargin: win.radius * 0.5; anchors.rightMargin: win.radius * 0.5
            height: 1; color: Theme.sheen
        }

        // Stop backdrop click
        MouseArea { anchors.fill: parent }

        Column {
            anchors.fill: parent
            anchors.margins: 16 * win.scl
            spacing: 12 * win.scl

            // Search bar
            Rectangle {
                width: parent.width; height: 44 * win.scl
                radius: 12 * win.scl
                color: Theme.frameBg
                border.width: 1
                border.color: searchField.activeFocus
                    ? Qt.alpha(Theme.onGlow, 0.5) : Theme.frameBorder
                Behavior on border.color { ColorAnimation { duration: Motion.fast } }

                Row {
                    anchors.fill: parent; anchors.margins: 12 * win.scl; spacing: 10 * win.scl

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "󰍉"; color: Theme.faint
                        font.pixelSize: 18 * win.scl; font.family: Theme.font
                    }

                    TextField {
                        id: searchField
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 32 * win.scl
                        background: null; padding: 0
                        color: Theme.cream
                        font.pixelSize: 15 * win.scl; font.family: Theme.font
                        placeholderText: "Rechercher une app…"
                        placeholderTextColor: Theme.faint
                        selectByMouse: true; selectionColor: Theme.vermLit

                        onTextChanged: {
                            root.query = text
                            root.selectedIndex = 0
                            grid.positionViewAtBeginning()
                        }
                        Keys.onReturnPressed: {
                            if (root.results.length > 0)
                                root.launch(root.results[root.selectedIndex])
                        }
                        Keys.onUpPressed: {
                            Keys.onUpPressed:   root.selectedIndex = Math.max(0, root.selectedIndex - 1)
                            grid.positionViewAtIndex(root.selectedIndex, GridView.Contain)
                        }
                        Keys.onDownPressed: {
                            Keys.onDownPressed: root.selectedIndex = Math.min(root.results.length - 1, root.selectedIndex + 1)
                            grid.positionViewAtIndex(root.selectedIndex, GridView.Contain)
                        }
                        Keys.onLeftPressed: {
                            root.selectedIndex = Math.max(0, root.selectedIndex - 1)
                            grid.positionViewAtIndex(root.selectedIndex, GridView.Contain)
                        }
                        Keys.onRightPressed: {
                            root.selectedIndex = Math.min(root.results.length - 1, root.selectedIndex + 1)
                            grid.positionViewAtIndex(root.selectedIndex, GridView.Contain)
                        }
                        Keys.onEscapePressed: root.close()
                    }
                }
            }

            // Compteur + catégorie
            Row {
                width: parent.width; spacing: 8 * win.scl

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.results.length + " résultats"
                    color: Theme.faint
                    font.pixelSize: 10 * win.scl; font.family: Theme.font
                }
            }

            // Grille d'apps
            GridView {
                id: grid
                width: parent.width
                height: parent.height - 44 * win.scl - 22 * win.scl - 24 * win.scl
                cellWidth:  width / 5
                cellHeight: 88 * win.scl
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                model: root.results
                currentIndex: root.selectedIndex

                delegate: Item {
                    id: appCell
                    required property var modelData
                    required property int index
                    width: grid.cellWidth; height: grid.cellHeight

                    readonly property bool isSelected: index === root.selectedIndex
                    readonly property real scl: win.scl

                    Rectangle {
                        anchors.fill: parent; anchors.margins: 4 * scl
                        radius: 14 * scl
                        color: appCell.isSelected
                            ? Qt.alpha(Theme.onGlow, 0.16)
                            : (cH.hovered ? Qt.alpha(Theme.cream, 0.06) : "transparent")
                        border.width: appCell.isSelected ? 1 : 0
                        border.color: Qt.alpha(Theme.onGlow, 0.45)
                        Behavior on color { ColorAnimation { duration: Motion.fast } }
                    }

                    Column {
                        anchors.centerIn: parent; spacing: 6 * scl

                        Item {
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: 42 * scl; height: 42 * scl

                            Image {
                                id: aI; anchors.fill: parent
                                source: appCell.modelData.icon
                                    ? ("image://icon/" + appCell.modelData.icon) : ""
                                fillMode: Image.PreserveAspectFit
                                smooth: true; asynchronous: true
                                visible: status === Image.Ready && source !== ""
                            }
                            Rectangle {
                                visible: !aI.visible
                                anchors.fill: parent; radius: 10 * scl
                                color: Qt.alpha(Theme.onGlow, 0.15)
                                border.width: 1; border.color: Qt.alpha(Theme.onGlow, 0.3)
                                Text {
                                    anchors.centerIn: parent
                                    text: appCell.modelData.name
                                        ? appCell.modelData.name[0].toUpperCase() : "?"
                                    color: Theme.onGlow
                                    font.pixelSize: 18 * scl; font.family: Theme.font
                                    font.weight: Font.Bold
                                }
                            }
                        }

                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: appCell.modelData.name || ""
                            color: appCell.isSelected ? Theme.cream : Theme.subtle
                            font.pixelSize: 10 * scl; font.family: Theme.font
                            font.weight: appCell.isSelected ? Font.Bold : Font.Medium
                            elide: Text.ElideRight
                            width: grid.cellWidth - 8 * scl
                            horizontalAlignment: Text.AlignHCenter
                            maximumLineCount: 2; wrapMode: Text.WordWrap
                        }
                    }

                    HoverHandler { id: cH; onHoveredChanged: if (hovered) root.selectedIndex = appCell.index }
                    TapHandler { onTapped: root.launch(appCell.modelData) }
                }
            }
        }
    }

    // Data
    readonly property var allApps: {
        var out = []
        var entries = DesktopEntries.applications
        for (var i = 0; i < entries.values.length; i++) {
            var e = entries.values[i]
            if (!e || e.noDisplay || !e.name) continue
            out.push(e)
        }
        out.sort(function(a, b) { return a.name.localeCompare(b.name) })
        return out
    }

    readonly property var results: {
        var q = query.trim().toLowerCase()
        if (!q.length) return allApps.slice(0, 30)
        return allApps.filter(function(a) {
            return a.name.toLowerCase().indexOf(q) >= 0
                || (a.comment && a.comment.toLowerCase().indexOf(q) >= 0)
        }).slice(0, 30)
    }

    function launch(app) {
        var exec = app.executableName || app.name.toLowerCase().replace(/ /g, "-")
        launchProc.command = ["sh", "-c", "setsid -f " + exec + " >/dev/null 2>&1 &"]
        launchProc.running = false; launchProc.running = true
        close()
    }

    function show() {
        open = true
        query = ""
        Qt.callLater(function() { searchField.forceActiveFocus() })
    }

    function close() {
        open = false
        searchField.text = ""
        query = ""
        selectedIndex = 0
    }

    Process { id: launchProc; command: ["sh", "-c", "true"] }


}