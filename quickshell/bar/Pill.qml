pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Effects
import Quickshell.Hyprland
import Quickshell.Services.Mpris
import "./surfaces"
import "../Singletons"

Item {
    id: pill

    property real s: 1
    property string screenName: ""
    property string surface: ""
    property bool hovered: false
    property bool pinned: false
    property bool armed: false          // évite les popups au démarrage

    signal requestSurface(string name)
    signal requestClose()

    Timer { interval: 4000; running: true; onTriggered: pill.armed = true }

    // ── État ──
    readonly property bool held: pinned
    readonly property bool surfaceOpen: surface.length > 0
    readonly property bool ccOpen:        surface === "controlcenter"
    readonly property bool wallpaperOpen: surface === "wallpaper"
    readonly property bool themeOpen:     surface === "theme"
    readonly property bool launcherOpen:  surface === "launcher"
    readonly property bool calendarOpen:  surface === "calendar"
    readonly property bool clipboardOpen: surface === "clipboard"
    readonly property bool wifiOpen:      surface === "wifi"
    readonly property bool btOpen:        surface === "bluetooth"
    readonly property bool audioOpen:     surface === "audio"
    readonly property bool timerOpen:     surface === "timer"
    readonly property bool fontsOpen:     surface === "fonts"
    readonly property bool powerOpen:     surface === "power"

    // ── Navigation retour (CC → Wi-Fi → retour) ──
    property var surfaceStack: []
    property bool navigating: false
    function pushSurface(name) {
        if (surface.length > 0) { var st = surfaceStack.slice(); st.push(surface); surfaceStack = st }
        navigating = true; requestSurface(name); navigating = false
    }
    function popSurface() {
        if (surfaceStack.length === 0) { requestClose(); return }
        var st = surfaceStack.slice(); var prev = st.pop(); surfaceStack = st
        navigating = true; requestSurface(prev); navigating = false
    }
    onSurfaceChanged: if (surface === "" || !navigating) surfaceStack = []

    // ── Lecteur ──
    readonly property var mprisPlayer: {
        var list = Mpris.players.values
        if (!list || list.length === 0) return null
        for (var i = 0; i < list.length; i++)
            if (list[i] && list[i].isPlaying) return list[i]
        return list[0]
    }
    readonly property bool hasMusic: mprisPlayer !== null

    // ── Popups (3 s max) ──
    readonly property bool toastActive: Notifs.popups.length > 0 && !held && !surfaceOpen
    readonly property var toastNotif: Notifs.popups.length > 0 ? Notifs.popups[Notifs.popups.length - 1] : null

    property bool eventActive: false
    property string eventIcon: ""
    property string eventTitle: ""
    property string eventSub: ""
    property color eventColor: Theme.onGlow
    function showEvent(icon, title, sub, color) {
        if (!armed || surfaceOpen) return
        eventIcon = icon; eventTitle = title; eventSub = sub; eventColor = color
        eventActive = true; eventTimer.restart()
    }
    Timer { id: eventTimer; interval: 3000; onTriggered: pill.eventActive = false }

    Timer { id: toastTimer; interval: 3000
        onTriggered: if (Notifs.popups.length > 0) Notifs.removePopup(Notifs.popups[Notifs.popups.length - 1]) }
    Connections {
        target: Notifs
        function onPopupsChanged() { if (Notifs.popups.length > 0) toastTimer.restart() }
    }

    // Batterie : branché / débranché (délai pour laisser UPower calculer l'estimation)
    Connections {
        target: Battery
        function onChargingChanged() { if (Battery.present) plugTimer.restart() }
    }
    Timer {
        id: plugTimer; interval: 1200
        onTriggered: {
            if (Battery.charging)
                pill.showEvent("󰂄", "En charge · " + Battery.pct + "%",
                    Battery.hasTime ? Battery.timeStr + " avant la charge complète" : "Branché", "#4ade80")
            else
                pill.showEvent("󰁹", "Débranché · " + Battery.pct + "%",
                    Battery.hasTime ? Battery.timeStr + " d'autonomie restante" : "Sur batterie", Theme.bright)
        }
    }
    Connections {
        target: WifiStatus
        function onSsidChanged() {
            if (WifiStatus.connected && WifiStatus.ssid.length > 0)
                pill.showEvent("󰤨", "Connecté au Wi-Fi", WifiStatus.ssid, Theme.onGlow)
        }
    }
    Connections {
        target: BluetoothStatus
        function onDeviceNameChanged() {
            if (BluetoothStatus.deviceName.length > 0)
                pill.showEvent("󰂯", "Appareil connecté", BluetoothStatus.deviceName, Theme.onGlow)
        }
    }

    // Popup média (changement de piste, 3 s)
    property bool mediaPopupActive: false
    property string mediaKey: ""
    Connections {
        target: pill.mprisPlayer
        function onTrackTitleChanged() {
            if (!pill.armed || !pill.mprisPlayer || pill.surfaceOpen) return
            var k = pill.mprisPlayer.trackTitle + "|" + pill.mprisPlayer.trackArtist
            if (k === pill.mediaKey) return
            pill.mediaKey = k; pill.mediaPopupActive = true; mediaTimer.restart()
        }
    }
    Timer { id: mediaTimer; interval: 3000; onTriggered: pill.mediaPopupActive = false }

    // OSD volume / luminosité
    property bool osdFlashing: false
    property string osdKind: "volume"

    // OSD workspace
    property bool wsOsdActive: false
    Connections {
        target: Hyprland
        function onFocusedWorkspaceChanged() {
            if (pill.surfaceOpen || pill.held) return
            pill.wsOsdActive = true; wsTimer.restart()
        }
    }
    Timer { id: wsTimer; interval: 1800; onTriggered: pill.wsOsdActive = false }
    readonly property var populatedWs: {
        var out = ({})
        var cl = Hyprland.toplevels.values
        for (var i = 0; i < cl.length; i++)
            if (cl[i] && cl[i].workspace) out[cl[i].workspace.id] = true
        return out
    }

    // ── Hover (sans repasser par la forme hover après une surface) ──
    property bool hoverLatch: false
    property bool hoverSuppressed: false
    readonly property bool expanded: surfaceOpen || held || (hoverLatch && !hoverSuppressed)

    onHoveredChanged: {
        if (hovered) { if (!hoverSuppressed) { hoverLatch = true; graceTimer.stop() } }
        else { hoverSuppressed = false; graceTimer.restart() }
    }
    onSurfaceOpenChanged: if (!surfaceOpen) { hoverLatch = false; hoverSuppressed = hovered }
    Timer {
        id: graceTimer; interval: 300
        onTriggered: {
            if (pill.morphCloseness < 0.95) { graceTimer.restart(); return }
            pill.hoverLatch = false
        }
    }

    readonly property string pillMode: {
        if (Gaming.active)                  return "gaming"
        if (surfaceOpen)                    return surface
        if (toastActive)                    return "toast"
        if (eventActive && !held)           return "event"
        if (mediaPopupActive && !held)      return "mediaPopup"
        if (wsOsdActive && !held)           return "workspace"
        if (osdFlashing && !held)           return "osd"
        if (expanded)                       return "hover"
        return "rest"
    }

    // ── Tailles ──
    readonly property real restW: 200 * s
    readonly property real restH: 38 * s
    readonly property real hoverW: hoverRow.implicitWidth + 72 * s
    readonly property real hoverH: 64 * s

    readonly property size targetSize: {
        switch (pillMode) {
        case "controlcenter": return Qt.size(430 * s, 660 * s)
        case "wallpaper":     return Qt.size(780 * s, 300 * s)
        case "theme":         return Qt.size(440 * s, 450 * s)
        case "launcher":      return Qt.size(480 * s, 500 * s)
        case "calendar":      return Qt.size(300 * s, 300 * s)
        case "clipboard":     return Qt.size(400 * s, 420 * s)
        case "wifi":          return Qt.size(420 * s, 480 * s)
        case "bluetooth":     return Qt.size(420 * s, 480 * s)
        case "audio":         return Qt.size(400 * s, 460 * s)
        case "timer":         return Qt.size(300 * s, 340 * s)
        case "fonts":         return Qt.size(420 * s, 540 * s)
        case "power":         return Qt.size(580 * s, 168 * s)
        case "toast":
        case "event":         return Qt.size(430 * s, 92 * s)
        case "mediaPopup":    return Qt.size(400 * s, 108 * s)
        case "workspace":     return Qt.size(300 * s, 60 * s)
        case "osd":           return Qt.size(osd.desiredW, osd.desiredH)
        case "hover":         return Qt.size(hoverW, hoverH)
        case "gaming":        return Qt.size(restW, restH)
        }
        return Qt.size(Math.max(restW, restRow.implicitWidth + 40 * s), restH)
    }
    readonly property real targetW: targetSize.width
    readonly property real targetH: targetSize.height

    // Morph ease-out avec overshoot
    property real animW: targetW
    property real animH: targetH
    Behavior on animW { NumberAnimation { duration: Motion.morph + 120; easing.type: Easing.OutBack; easing.overshoot: 0.9 } }
    Behavior on animH { NumberAnimation { duration: Motion.morph + 120; easing.type: Easing.OutBack; easing.overshoot: 0.9 } }
    width: Math.max(restH, animW)
    height: Math.max(restH * 0.8, animH)

    readonly property real morphCloseness: {
        var d = Math.max(Math.abs(animW - targetW), Math.abs(animH - targetH))
        return 1 - Math.min(1, d / (110 * s))
    }
    readonly property bool popupMode: pillMode === "toast" || pillMode === "event" || pillMode === "mediaPopup"
    readonly property real morphRadius: Math.min(height / 2, surfaceOpen ? 24 * s : (popupMode ? 30 * s : 20 * s))

    // ── Corps + ombre ──
        // ── Corps : opaque, ou "liquid glass" ──
    Rectangle {
        id: body
        anchors.fill: parent
        radius: pill.morphRadius
        readonly property bool glass: GlassMode.enabled

        gradient: Gradient {
            GradientStop { position: 0.0; color: body.glass ? Qt.alpha(Theme.cardTop, 0.56) : Theme.cardTop }
            GradientStop { position: 1.0; color: body.glass ? Qt.alpha(Theme.cardBot, 0.48) : Theme.cardBot }
        }
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "#000000"
            shadowOpacity: GlassMode.enabled ? 0.35 : 0.8
            shadowBlur: 1.0
            shadowVerticalOffset: 10 * pill.s
            shadowScale: 1.03
        }

        // liseré de verre (seulement en mode glass)
        Rectangle {
            anchors.fill: parent; radius: parent.radius; color: "transparent"
            visible: body.glass
            border.width: 1; border.color: Qt.rgba(1, 1, 1, 0.20)
        }
        // reflet spéculaire sur la moitié haute
        Rectangle {
            anchors.top: parent.top; anchors.left: parent.left; anchors.right: parent.right
            anchors.margins: 1
            height: parent.height * 0.5; radius: Math.max(0, parent.radius - 1)
            visible: body.glass
            gradient: Gradient {
                GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, 0.20) }
                GradientStop { position: 1.0; color: Qt.rgba(1, 1, 1, 0.0) }
            }
        }
        Rectangle {
            anchors.top: parent.top; anchors.left: parent.left; anchors.right: parent.right
            anchors.topMargin: 1
            anchors.leftMargin: body.radius * 0.6; anchors.rightMargin: body.radius * 0.6
            height: 1; color: Theme.sheen
        }
    }

    // ── REPOS ──
    Item {
        anchors.fill: parent
        opacity: pill.pillMode === "rest" ? Math.pow(pill.morphCloseness, 1.5) : 0
        visible: opacity > 0.01
        Behavior on opacity { NumberAnimation { duration: 200 } }

        Row {
            id: restRow
            anchors.centerIn: parent; spacing: 8 * pill.s

            Item {
                anchors.verticalCenter: parent.verticalCenter
                width: restCava.implicitWidth; height: 18 * pill.s
                visible: pill.hasMusic && Cava.active
                Row {
                    id: restCava
                    anchors.bottom: parent.bottom; spacing: 2 * pill.s
                    Repeater {
                        model: 5
                        Rectangle {
                            required property int index
                            anchors.bottom: parent.bottom
                            width: 3 * pill.s; radius: 1.5 * pill.s
                            color: Theme.vermLit; opacity: 0.9
                            height: 4 * pill.s + 14 * pill.s * ((Cava.levels && Cava.levels.length > index) ? Cava.levels[index] : 0)
                            Behavior on height { NumberAnimation { duration: 80; easing.type: Easing.OutCubic } }
                        }
                    }
                }
            }
            Text {
                id: restClock
                anchors.verticalCenter: parent.verticalCenter
                text: Qt.formatTime(new Date(), "HH:mm")
                color: Theme.bright; font.family: Theme.font
                font.pixelSize: 17 * pill.s; font.weight: Font.DemiBold; font.features: { "tnum": 1 }
                Timer { interval: 1000; running: pill.pillMode === "rest"; repeat: true
                        onTriggered: restClock.text = Qt.formatTime(new Date(), "HH:mm") }
            }
        }
    }

    // ── HOVER ──
    Item {
        anchors.fill: parent
        opacity: pill.pillMode === "hover" ? Math.pow(pill.morphCloseness, 1.2) : 0
        visible: opacity > 0.01
        Behavior on opacity { NumberAnimation { duration: Motion.fast } }

        Row {
            id: hoverRow
            anchors.centerIn: parent; spacing: 34 * pill.s

            // Gauche : workspaces, remplacés par le lecteur quand il y a du son
            Item {
                anchors.verticalCenter: parent.verticalCenter
                width: pill.hasMusic ? musicHint.implicitWidth : wsHint.implicitWidth
                height: 36 * pill.s
                Behavior on width { NumberAnimation { duration: Motion.standard; easing.type: Easing.OutCubic } }

                Workspaces {
                    id: wsHint
                    anchors.verticalCenter: parent.verticalCenter
                    screenName: pill.screenName; s: pill.s; gap: 9 * pill.s
                    opacity: pill.hasMusic ? 0 : 1; visible: opacity > 0.01
                    Behavior on opacity { NumberAnimation { duration: Motion.fast } }
                }

                Row {
                    id: musicHint
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 9 * pill.s
                    opacity: pill.hasMusic ? 1 : 0; visible: opacity > 0.01
                    Behavior on opacity { NumberAnimation { duration: Motion.fast } }

                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 34 * pill.s; height: width; radius: 10 * pill.s
                        color: Qt.alpha(Theme.onGlow, 0.2); clip: true
                        Image {
                            anchors.fill: parent
                            source: pill.mprisPlayer && pill.mprisPlayer.trackArtUrl ? pill.mprisPlayer.trackArtUrl : ""
                            fillMode: Image.PreserveAspectCrop; asynchronous: true
                            visible: status === Image.Ready
                        }
                    }
                    Row {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 2 * pill.s
                        Repeater {
                            model: 3
                            Rectangle {
                                required property int index
                                anchors.verticalCenter: parent.verticalCenter
                                width: 3 * pill.s; radius: 1.5 * pill.s; color: Theme.onGlow
                                height: 5 * pill.s + 12 * pill.s * ((Cava.levels && Cava.levels.length > index) ? Cava.levels[index] : 0.3)
                                Behavior on height { NumberAnimation { duration: 80 } }
                            }
                        }
                    }
                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 1 * pill.s
                        Text {
                            text: pill.mprisPlayer ? (pill.mprisPlayer.trackTitle || "") : ""
                            color: Theme.bright; font.pixelSize: 13 * pill.s; font.family: Theme.font; font.weight: Font.Bold
                            elide: Text.ElideRight; width: Math.min(implicitWidth, 140 * pill.s)
                        }
                        Text {
                            text: pill.mprisPlayer ? (pill.mprisPlayer.trackArtist || "") : ""
                            color: Theme.dim; font.pixelSize: 10 * pill.s; font.family: Theme.font
                            elide: Text.ElideRight; width: Math.min(implicitWidth, 140 * pill.s)
                        }
                    }
                    TapHandler { onTapped: if (pill.mprisPlayer) pill.mprisPlayer.togglePlaying() }
                }
            }

            // Centre : heure (clic → calendrier)
            Column {
                anchors.verticalCenter: parent.verticalCenter; spacing: 2 * pill.s
                Text {
                    id: hoverClock
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: Qt.formatTime(new Date(), "HH:mm")
                    color: Theme.bright; font.family: Theme.font
                    font.pixelSize: 24 * pill.s; font.weight: Font.Bold; font.features: { "tnum": 1 }
                    Timer { interval: 1000; running: pill.pillMode === "hover"; repeat: true
                            onTriggered: hoverClock.text = Qt.formatTime(new Date(), "HH:mm") }
                    MouseArea { anchors.fill: parent; anchors.margins: -8 * pill.s; cursorShape: Qt.PointingHandCursor
                                onClicked: pill.requestSurface("calendar") }
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: Qt.formatDate(new Date(), "ddd d MMM")
                    color: Theme.cream; font.family: Theme.font; font.pixelSize: 10 * pill.s; font.weight: Font.Medium
                    font.capitalization: Font.AllUppercase; font.letterSpacing: 1.6 * pill.s
                }
            }

            // Droite : batterie + wifi dans un container
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: statusRow.implicitWidth + 26 * pill.s; height: 36 * pill.s; radius: height / 2
                color: Theme.frameBg

                Row {
                    id: statusRow
                    anchors.centerIn: parent; spacing: 12 * pill.s

                    Item {
                        id: batt
                        visible: Battery.present
                        anchors.verticalCenter: parent.verticalCenter
                        width: 32 * pill.s; height: 17 * pill.s
                        readonly property color c: (Battery.charging || Battery.pct >= 100) ? "#4ade80" : (Battery.low ? Theme.vermLit : "#ffffff")

                        Rectangle { anchors.fill: parent; radius: 4 * pill.s; color: "transparent"; border.width: 1.4; border.color: batt.c }
                        Rectangle { anchors.left: parent.right; anchors.leftMargin: 1.5; anchors.verticalCenter: parent.verticalCenter
                                    width: 2 * pill.s; height: 6 * pill.s; radius: 1; color: batt.c }
                        Rectangle {
                            anchors.left: parent.left; anchors.top: parent.top; anchors.bottom: parent.bottom
                            anchors.margins: 2 * pill.s
                            width: (parent.width - 4 * pill.s) * (Battery.pct / 100)
                            radius: 2 * pill.s; color: batt.c; opacity: 0.9
                            Behavior on width { NumberAnimation { duration: Motion.fast } }
                        }
                        Text {
                            anchors.centerIn: parent
                            text: Battery.pct
                            color: "#ffffff"; style: Text.Outline; styleColor: Qt.rgba(0, 0, 0, 0.6)
                            font.pixelSize: 9 * pill.s; font.family: Theme.font; font.weight: Font.Bold
                            font.features: { "tnum": 1 }
                        }
                        MouseArea { anchors.fill: parent; anchors.margins: -6 * pill.s; cursorShape: Qt.PointingHandCursor
                                    onClicked: pill.requestSurface("controlcenter") }
                    }

                    Item {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 20 * pill.s; height: 20 * pill.s
                        Text {
                            anchors.centerIn: parent
                            text: WifiStatus.signalPct > 75 ? "󰤨" : (WifiStatus.signalPct > 50 ? "󰤥" : (WifiStatus.signalPct > 25 ? "󰤢" : (WifiStatus.connected ? "󰤟" : "󰤭")))
                            color: WifiStatus.connected ? "#ffffff" : Theme.faint
                            font.pixelSize: 17 * pill.s; font.family: Theme.font
                        }
                        MouseArea { anchors.fill: parent; anchors.margins: -6 * pill.s; cursorShape: Qt.PointingHandCursor
                                    onClicked: pill.requestSurface("controlcenter") }
                    }
                }
            }
        }
    }

        // ── POPUP notif / événement (plus gros, cloche dans un rond, pas d'app source) ──
    Item {
        id: popup
        anchors.fill: parent; anchors.margins: 14 * pill.s
        opacity: (pill.pillMode === "toast" || pill.pillMode === "event") ? Math.pow(pill.morphCloseness, 1.3) : 0
        visible: opacity > 0.01
        Behavior on opacity { NumberAnimation { duration: Motion.standard; easing.type: Motion.easeStandard } }

        readonly property bool isEvent: pill.pillMode === "event"
        readonly property string icon: isEvent ? pill.eventIcon : "󰂚"
        readonly property color accent: isEvent ? pill.eventColor : Theme.onGlow
        readonly property string title: isEvent ? pill.eventTitle
            : (pill.toastNotif ? (pill.toastNotif.summary || pill.toastNotif.body || "") : "")
        readonly property string sub: isEvent ? pill.eventSub
            : (pill.toastNotif && pill.toastNotif.summary ? (pill.toastNotif.body || "") : "")

        Rectangle {
            id: bell
            anchors.left: parent.left; anchors.verticalCenter: parent.verticalCenter
            width: 50 * pill.s; height: width; radius: width / 2
            color: Qt.alpha(popup.accent, 0.22)
            Text {
                anchors.centerIn: parent
                text: popup.icon; color: popup.accent
                font.pixelSize: 24 * pill.s; font.family: Theme.font
            }
        }
        Column {
            anchors.left: bell.right; anchors.leftMargin: 14 * pill.s
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: 3 * pill.s
            Text {
                text: popup.title
                color: Theme.bright; font.pixelSize: 16 * pill.s; font.family: Theme.font; font.weight: Font.Bold
                elide: Text.ElideRight; width: parent.width; maximumLineCount: 1
            }
            Text {
                visible: text.length > 0
                text: popup.sub
                color: Theme.dim; font.pixelSize: 12.5 * pill.s; font.family: Theme.font
                elide: Text.ElideRight; width: parent.width; maximumLineCount: 1
            }
        }
    }

    // ── POPUP média (style iPhone, 3 s) ──
    Item {
        id: media
        anchors.fill: parent; anchors.margins: 14 * pill.s
        opacity: pill.pillMode === "mediaPopup" ? Math.pow(pill.morphCloseness, 1.3) : 0
        visible: opacity > 0.01
        Behavior on opacity { NumberAnimation { duration: Motion.standard; easing.type: Motion.easeStandard } }

        readonly property var p: pill.mprisPlayer
        readonly property real pos: p && p.positionSupported ? p.position : 0
        readonly property real len: p && p.length > 0 ? p.length : 0
        function fmt(sec) {
            var s = Math.max(0, Math.floor(sec)); var r = s % 60
            return Math.floor(s / 60) + ":" + (r < 10 ? "0" : "") + r
        }

        // position n'est pas réactive : on émet positionChanged() pendant l'affichage
        Timer {
            interval: 500; repeat: true
            running: pill.pillMode === "mediaPopup" && !!media.p && media.p.isPlaying
            onTriggered: media.p.positionChanged()
        }

        Rectangle {
            id: art
            anchors.left: parent.left; anchors.verticalCenter: parent.verticalCenter
            width: 70 * pill.s; height: width; radius: 16 * pill.s; clip: true
            color: Qt.alpha(Theme.onGlow, 0.2)
            Image {
                id: artImg
                anchors.fill: parent
                source: media.p && media.p.trackArtUrl ? media.p.trackArtUrl : ""
                fillMode: Image.PreserveAspectCrop; asynchronous: true
                visible: status === Image.Ready
            }
            Text {
                anchors.centerIn: parent; visible: artImg.status !== Image.Ready
                text: "󰎈"; color: Theme.onGlow; font.pixelSize: 26 * pill.s; font.family: Theme.font
            }
        }

        Column {
            id: mcol
            anchors.left: art.right; anchors.leftMargin: 14 * pill.s
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: 3 * pill.s

            Text {
                text: media.p ? (media.p.trackTitle || "") : ""
                color: Theme.bright; font.pixelSize: 15 * pill.s; font.family: Theme.font; font.weight: Font.Bold
                elide: Text.ElideRight; width: parent.width
            }
            Text {
                text: media.p ? (media.p.trackArtist || "") : ""
                color: Theme.dim; font.pixelSize: 12 * pill.s; font.family: Theme.font
                elide: Text.ElideRight; width: parent.width
            }
            Item {
                width: parent.width; height: 14 * pill.s
                Text {
                    id: tEl
                    anchors.left: parent.left; anchors.verticalCenter: parent.verticalCenter
                    text: media.fmt(media.pos)
                    color: Theme.dim; font.pixelSize: 10 * pill.s; font.family: Theme.font; font.features: { "tnum": 1 }
                }
                Text {
                    id: tRem
                    anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
                    text: "-" + media.fmt(media.len - media.pos)
                    color: Theme.dim; font.pixelSize: 10 * pill.s; font.family: Theme.font; font.features: { "tnum": 1 }
                }
                Rectangle {
                    anchors.left: tEl.right; anchors.leftMargin: 8 * pill.s
                    anchors.right: tRem.left; anchors.rightMargin: 8 * pill.s
                    anchors.verticalCenter: parent.verticalCenter
                    height: 4 * pill.s; radius: 2 * pill.s; color: Theme.threadBg
                    Rectangle {
                        anchors.left: parent.left; anchors.top: parent.top; anchors.bottom: parent.bottom
                        width: media.len > 0 ? parent.width * Math.min(1, media.pos / media.len) : 0
                        radius: parent.radius; color: Theme.bright
                    }
                }
            }
            Item {
                width: parent.width; height: 24 * pill.s
                Row {
                    anchors.centerIn: parent; spacing: 28 * pill.s
                    Text {
                        text: "󰒮"; color: Theme.cream; font.pixelSize: 17 * pill.s; font.family: Theme.font
                        TapHandler { onTapped: if (media.p) media.p.previous() }
                    }
                    Text {
                        text: media.p && media.p.isPlaying ? "󰏤" : "󰐊"
                        color: Theme.bright; font.pixelSize: 20 * pill.s; font.family: Theme.font
                        TapHandler { onTapped: if (media.p) media.p.togglePlaying() }
                    }
                    Text {
                        text: "󰒭"; color: Theme.cream; font.pixelSize: 17 * pill.s; font.family: Theme.font
                        TapHandler { onTapped: if (media.p) media.p.next() }
                    }
                }
            }
        }
    }

    // ── OSD volume / luminosité ──
    Item {
        anchors.fill: parent; anchors.margins: 12 * pill.s
        opacity: pill.pillMode === "osd" ? Math.pow(pill.morphCloseness, 1.3) : 0
        visible: opacity > 0.01
        Behavior on opacity { NumberAnimation { duration: Motion.standard; easing.type: Motion.easeStandard } }

        Osd {
            id: osd
            anchors.fill: parent
            s: pill.s; screenName: pill.screenName
            suppressed: pill.surfaceOpen || pill.held
            onFlashingChanged: pill.osdFlashing = flashing
            onKindChanged: pill.osdKind = kind
        }
    }

        // ── OSD workspace : 1-5 sur l'écran principal, 6-10 sur l'extension ──
    Item {
        id: wsOsd
        anchors.fill: parent
        opacity: pill.pillMode === "workspace" ? Math.pow(pill.morphCloseness, 1.3) : 0
        visible: opacity > 0.01
        Behavior on opacity { NumberAnimation { duration: Motion.standard; easing.type: Motion.easeStandard } }

        readonly property int base: (Hyprland.focusedWorkspace && Hyprland.focusedWorkspace.id > 0)
            ? Math.floor((Hyprland.focusedWorkspace.id - 1) / 5) * 5 : 0

        Row {
            anchors.centerIn: parent; spacing: 9 * pill.s
            Repeater {
                model: 5
                delegate: Item {
                    id: wsd
                    required property int index
                    readonly property int wsId: wsOsd.base + wsd.index + 1
                    readonly property bool isActive: !!Hyprland.focusedWorkspace && wsd.wsId === Hyprland.focusedWorkspace.id
                    readonly property bool hasWindows: pill.populatedWs[wsd.wsId] === true
                    width: isActive ? 44 * pill.s : 18 * pill.s
                    height: 40 * pill.s
                    Behavior on width { NumberAnimation { duration: Motion.standard; easing.type: Easing.OutBack; easing.overshoot: 1.6 } }

                    Rectangle {
                        anchors.centerIn: parent
                        width: parent.width
                        height: wsd.isActive ? 34 * pill.s : 16 * pill.s
                        radius: wsd.isActive ? 10 * pill.s : 6 * pill.s
                        color: wsd.isActive ? Theme.vermLit : (wsd.hasWindows ? Qt.alpha(Theme.bright, 0.55) : Qt.alpha(Theme.cream, 0.2))
                        Behavior on height { NumberAnimation { duration: Motion.standard; easing.type: Easing.OutBack } }
                        Behavior on color  { ColorAnimation { duration: Motion.fast } }
                        Text {
                            anchors.centerIn: parent; visible: wsd.isActive
                            text: wsd.wsId
                            color: Theme.cardTop; font.pixelSize: 15 * pill.s; font.family: Theme.font; font.weight: Font.Bold
                        }
                    }
                }
            }
        }
    }

    // ── GAMING (barre minimale : workspaces, heure, sortie) ──
    Item {
        anchors.fill: parent
        opacity: pill.pillMode === "gaming" ? Math.pow(pill.morphCloseness, 1.2) : 0
        visible: opacity > 0.01
        Behavior on opacity { NumberAnimation { duration: Motion.fast } }

        Row {
            anchors.centerIn: parent; spacing: 14 * pill.s
            Workspaces {
                anchors.verticalCenter: parent.verticalCenter
                screenName: pill.screenName; s: pill.s; gap: 5 * pill.s
            }
            Text {
                id: gamingClock
                anchors.verticalCenter: parent.verticalCenter
                text: Qt.formatTime(new Date(), "HH:mm")
                color: Theme.bright; font.family: Theme.font
                font.pixelSize: 14 * pill.s; font.weight: Font.DemiBold; font.features: { "tnum": 1 }
                Timer { interval: 1000; running: pill.pillMode === "gaming"; repeat: true
                        onTriggered: gamingClock.text = Qt.formatTime(new Date(), "HH:mm") }
            }
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 20 * pill.s; height: width; radius: 5 * pill.s
                color: exitA.containsMouse ? Qt.alpha(Theme.vermLit, 0.35) : Qt.alpha(Theme.vermLit, 0.15)
                Text { anchors.centerIn: parent; text: "✕"; color: Theme.vermLit; font.pixelSize: 10 * pill.s; font.family: Theme.font }
                MouseArea { id: exitA; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Gaming.disable() }
            }
        }
    }

    // ── SURFACES (toutes instanciées) ──
    ControlCenter {
        id: cc
        s: pill.s; open: pill.ccOpen; morphCloseness: pill.morphCloseness
        onRequestClose:      pill.requestClose()
        onOpenWallpaper:     pill.pushSurface("wallpaper")
        onOpenThemeSwitcher: pill.pushSurface("theme")
        onOpenWifi:          pill.pushSurface("wifi")
        onOpenBluetooth:     pill.pushSurface("bluetooth")
        onOpenClipboard:     pill.pushSurface("clipboard")
        onOpenAudio:         pill.pushSurface("audio")
        onOpenFonts:         pill.pushSurface("fonts")
        onOpenPower:         pill.pushSurface("power")
    }
    // l'heure du CC ramène à la pill hover (signal ajouté au CC dans le prochain message)
    Connections { target: cc; ignoreUnknownSignals: true; function onOpenHover() { pill.goHover() } }

    WallpaperPicker  { s: pill.s; open: pill.wallpaperOpen; morphCloseness: pill.morphCloseness; onRequestClose: pill.popSurface() }
    ThemeSwitcher    { s: pill.s; open: pill.themeOpen;     morphCloseness: pill.morphCloseness; onRequestClose: pill.popSurface() }
    WifiManager      { s: pill.s; open: pill.wifiOpen;      morphCloseness: pill.morphCloseness; onRequestClose: pill.popSurface() }
    BluetoothManager { s: pill.s; open: pill.btOpen;        morphCloseness: pill.morphCloseness; onRequestClose: pill.popSurface() }
    AudioManager     { s: pill.s; open: pill.audioOpen;     morphCloseness: pill.morphCloseness; onRequestClose: pill.popSurface() }
    FontPicker       { s: pill.s; open: pill.fontsOpen;     morphCloseness: pill.morphCloseness; onRequestClose: pill.popSurface() }
    PowerMenu        { s: pill.s; open: pill.powerOpen;     morphCloseness: pill.morphCloseness; onRequestClose: pill.requestClose() }
    Launcher         { s: pill.s; open: pill.launcherOpen;  morphCloseness: pill.morphCloseness; onRequestClose: pill.requestClose() }
    ClipboardSurface { s: pill.s; open: pill.clipboardOpen; morphCloseness: pill.morphCloseness; onRequestClose: pill.requestClose() }
    CalendarSurface  { s: pill.s; open: pill.calendarOpen;  morphCloseness: pill.morphCloseness; onRequestClose: pill.requestClose() }
    TimerStopwatch   { s: pill.s; open: pill.timerOpen;     morphCloseness: pill.morphCloseness; onRequestClose: pill.requestClose() }

    // Retour direct à la forme hover (clic sur l'heure du CC)
    function goHover() {
        requestClose()
        Qt.callLater(function () { pill.hoverSuppressed = false; pill.hoverLatch = true })
    }

    TapHandler {
        enabled: !pill.surfaceOpen
        gesturePolicy: TapHandler.WithinBounds
        onTapped: pill.pinned = !pill.pinned
    }
}