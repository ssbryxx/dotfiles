//@ pragma UseQApplication
import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Io
import "Singletons"
import "bar"
import "alttab"
import "lockscreen"

ShellRoot {
    id: root

    property string openMon: ""
    property string openSurface: ""
    property bool altTabOpen: false
    property string altTabMon: ""

    function focusedMonName() {
        var m = Hyprland.focusedMonitor
        return m ? m.name : ""
    }

    function toggleSurface(mon, surface) {
        if (root.openMon === mon && root.openSurface === surface) { root.close(); return }
        root.openMon = mon
        root.openSurface = surface
    }

    function close() {
        root.openMon = ""
        root.openSurface = ""
    }

    function openAltTab(mon) {
        root.altTabMon = mon
        root.altTabOpen = true
    }

    function closeAltTab() {
        root.altTabOpen = false
        root.altTabMon = ""
    }

    // Refresh Hyprland sur les événements pertinents
    readonly property var refreshEvents: ({
        workspace: true, workspacev2: true, focusedmon: true, focusedmonv2: true,
        openwindow: true, closewindow: true, movewindow: true, fullscreen: true,
        monitoradded: true, monitorremoved: true
    })

    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (root.refreshEvents[event.name]) {
                Hyprland.refreshMonitors()
                Hyprland.refreshWorkspaces()
                Hyprland.refreshToplevels()
            }
        }
    }

    // GlobalShortcuts
    GlobalShortcut {
        name: "controlcenter"
        onPressed: root.toggleSurface(root.focusedMonName(), "controlcenter")
    }
    GlobalShortcut {
        name: "wallpaper"
        onPressed: root.toggleSurface(root.focusedMonName(), "wallpaper")
    }
    GlobalShortcut {
        name: "launcher"
        onPressed: root.toggleSurface(root.focusedMonName(), "launcher")
    }
    GlobalShortcut {
        name: "lockscreen"
        onPressed: lockWin.lock()
    }
    GlobalShortcut {
        name: "clipboard"
        onPressed: root.toggleSurface(root.focusedMonName(), "clipboard")
    }
    GlobalShortcut {
        name: "theme"
        onPressed: root.toggleSurface(root.focusedMonName(), "theme")
    }
    GlobalShortcut {
        name: "gaming"
        onPressed: Gaming.active ? Gaming.disable() : Gaming.enable()
    }

    Component.onCompleted: {
    CrtShader.apply(false)
    FontManager.applyForTheme(Theme.active)
    ThemeManager.refreshMeta(false)   // charge l'état ; ThemeManager réapplique le fond à +1,5 s
    }
    
    GlobalShortcut {
       name: "power"
       onPressed: root.toggleSurface(root.focusedMonName(), "power")
    }
    GlobalShortcut {
        name: "timer"
        onPressed: root.toggleSurface(root.focusedMonName(), "timer") 
    }
    GlobalShortcut {
        name: "alttab"
        onPressed: {
            if (!root.altTabOpen)
                root.openAltTab(root.focusedMonName())
        }
    }

    // Helper fullscreen par moniteur
    function isFullscreenOnMonitor(monName) {
        var mons = Hyprland.monitors.values
        for (var i = 0; i < mons.length; i++) {
            if (mons[i].name !== monName) continue
            var ws = mons[i].activeWorkspace
            var o = ws ? ws.lastIpcObject : null
            return o ? !!o.hasfullscreen : false
        }
        return false
    }

    // ═══════════════════════
    // RESERVE — espace tiling
    // ═══════════════════════
    Variants {
        model: Quickshell.screens
        PanelWindow {
            id: reserve
            required property var modelData

            readonly property real s: modelData ? (modelData.height / 1080) * Flags.uiScale : 1
            readonly property real topGap:  8 * s
            readonly property real restH:  38 * s
            readonly property bool isFullscreen: root.isFullscreenOnMonitor(modelData.name)

            screen: modelData
            color: "transparent"
            exclusionMode: ExclusionMode.Normal
            exclusiveZone: isFullscreen ? 0 : restH + topGap
            aboveWindows: true
            anchors { top: true; left: true; right: true }
            implicitHeight: isFullscreen ? 0 : restH + topGap
            mask: emptyR
            Region { id: emptyR }
        }
    }

    // ═══════════════════════
    // OVERLAY — pill
    // ═══════════════════════
    Variants {
        model: Quickshell.screens
        PanelWindow {
            id: overlay
            required property var modelData

            readonly property real s: modelData ? (modelData.height / 1080) * Flags.uiScale : 1
            readonly property real topGap: 8 * s
            readonly property string surface: root.openMon === modelData.name ? root.openSurface : ""
            readonly property bool surfaceOpen: surface.length > 0
            readonly property bool modal: surfaceOpen || pill.held
            readonly property bool isFullscreen: root.isFullscreenOnMonitor(modelData.name)

            screen: modelData
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: surfaceOpen
                ? WlrKeyboardFocus.Exclusive
                : WlrKeyboardFocus.OnDemand
            WlrLayershell.namespace: "pill"
            anchors { top: true; left: true; right: true; bottom: true }
            mask: modal ? fullR : pillR

            Region {
                id: pillR
                readonly property real bW: Math.max(pill.width, pill.targetW)
                x: pill.x + (pill.width - bW) / 2
                y: pill.y
                width: bW
                height: Math.max(pill.height, pill.targetH)
            }

            Region { id: fullR; width: overlay.width; height: overlay.height }

            // Clic en dehors ferme
            MouseArea {
                anchors.fill: parent
                enabled: overlay.modal && !overlay.isFullscreen
                acceptedButtons: Qt.AllButtons
                onPressed: (mouse) => {
                    var inside = mouse.x >= pillR.x
                        && mouse.x <= pillR.x + pillR.width
                        && mouse.y >= pillR.y
                        && mouse.y <= pillR.y + pillR.height
                    if (!inside) root.close()
                    else if (overlay.surfaceOpen && mouse.y <= pillR.y + 40 * pill.s)
                        root.close()
                }
            }

            FocusScope {
                id: focusScope
                anchors.fill: parent
                focus: overlay.surfaceOpen
                enabled: !overlay.isFullscreen   

                HoverHandler { onHoveredChanged: pill.hovered = hovered }
                Keys.onEscapePressed: root.close()

                Pill {
                    id: pill
                    anchors.top: parent.top
                    anchors.topMargin: overlay.topGap
                    anchors.horizontalCenter: parent.horizontalCenter
                    s: overlay.s
                    screenName: overlay.modelData.name
                    surface: overlay.surface
                    opacity: overlay.isFullscreen ? 0 : 1
                    Behavior on opacity { NumberAnimation { duration: Motion.standard } }
                    onRequestSurface: (name) => root.toggleSurface(overlay.modelData.name, name)
                    onRequestClose: root.close()
                }
            }

            onSurfaceOpenChanged: if (surfaceOpen) focusScope.forceActiveFocus()
        }
    }

    // ═══════════════════════
    // ALT+TAB
    // ═══════════════════════
    Variants {
        model: Quickshell.screens
        PanelWindow {
            id: atWin
            required property var modelData

            readonly property real s: modelData ? (modelData.height / 1080) * Flags.uiScale : 1
            readonly property bool isActive: root.altTabOpen && root.altTabMon === modelData.name

            screen: modelData
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: isActive
                ? WlrKeyboardFocus.Exclusive
                : WlrKeyboardFocus.None
            WlrLayershell.namespace: "alttab"
            anchors { top: true; left: true; right: true; bottom: true }
            visible: isActive
            mask: isActive ? fullAR : emptyAR

            Region { id: emptyAR }
            Region { id: fullAR; width: atWin.width; height: atWin.height }

            Rectangle {
                anchors.fill: parent
                color: Qt.rgba(0, 0, 0, 0.35)
                opacity: isActive ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: Motion.fast } }
                MouseArea { anchors.fill: parent; onClicked: root.closeAltTab() }
            }

            AltTab {
                id: atWidget
                anchors.centerIn: parent
                s: atWin.s
                open: atWin.isActive
                onClose: root.closeAltTab()
            }

            Keys.onPressed: (e) => {
                if (!isActive) return
                if (e.key === Qt.Key_Tab) {
                    if (e.modifiers & Qt.ShiftModifier) atWidget.prev()
                    else atWidget.next()
                    e.accepted = true
                    return
                }
                e.accepted = false
            }
            Keys.onReleased: (e) => {
                if (!isActive) return
                if (e.key === Qt.Key_Alt) {
                    atWidget.activate()
                    e.accepted = true
                }
            }
            Keys.onEscapePressed: root.closeAltTab()
        }
    }

    // ═══════════════════════
    // LOCKSCREEN
    // ═══════════════════════
    Lockscreen { id: lockWin }


}