pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Services.Pipewire
import Quickshell.Services.Mpris
import "../"
import "controlcenter"
import "../../Singletons"

PillSurface {
    id: root
    mTop: 16; mLeft: 16; mRight: 16; mBottom: 16

    signal openHover()
    signal openWallpaper()
    signal openThemeSwitcher()
    signal openWifi()
    signal openBluetooth()
    signal openClipboard()
    signal openAudio()
    signal openFonts()
    signal openPower()
    signal openTimer()
    signal openCalendar()

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property real vol: sink && sink.audio ? sink.audio.volume : 0
    readonly property bool muted: sink && sink.audio ? sink.audio.muted : false

    onActiveChanged: {
        BluetoothStatus.watching = active
        if (active) { BluetoothStatus.refresh(); Brightness.refresh() }
    }

    function fmt(sec) {
        var s = Math.max(0, Math.floor(sec)); var r = s % 60
        return Math.floor(s / 60) + ":" + (r < 10 ? "0" : "") + r
    }

    Flickable {
        anchors.fill: parent
        contentHeight: col.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        Column {
            id: col
            width: parent.width
            spacing: 12 * root.s

            CCHeader { width: parent.width; s: root.s; onCloseRequested: root.requestClose(); onClockClicked: root.openHover() }

            Row {
                width: parent.width; height: 64 * root.s; spacing: 8 * root.s
                CCToggle {
                    width: (parent.width - 8 * root.s) / 2; height: parent.height; s: root.s
                    on: WifiStatus.connected
                    icon: WifiStatus.connected ? "󰤨" : "󰤭"
                    label: "Wi-Fi"; sublabel: WifiStatus.ssid
                    onTapped: root.openWifi()
                }
                CCToggle {
                    width: (parent.width - 8 * root.s) / 2; height: parent.height; s: root.s
                    on: BluetoothStatus.powered
                    icon: BluetoothStatus.powered ? "󰂯" : "󰂲"
                    label: "Bluetooth"; sublabel: BluetoothStatus.deviceName
                    onTapped: root.openBluetooth()
                }
            }

            Row {
                width: parent.width; height: 56 * root.s; spacing: 8 * root.s
                CCToggle {
                    width: (parent.width - 8 * root.s) / 2; height: parent.height; s: root.s
                    on: Flags.dnd; icon: "󰂛"; label: "Ne pas déranger"
                    onTapped: Flags.dnd = !Flags.dnd
                }
                CCToggle {
                    width: (parent.width - 8 * root.s) / 2; height: parent.height; s: root.s
                    on: Gaming.active; icon: "󰊗"; label: "Gaming"
                    onTapped: Gaming.active ? Gaming.disable() : Gaming.enable()
                }
            }

            Row {
                width: parent.width; height: 56 * root.s; spacing: 8 * root.s
                CCToggle {
                    width: (parent.width - 8 * root.s) / 2; height: parent.height; s: root.s
                    on: CrtShader.enabled; icon: "󰍹"; label: "Shader CRT"
                    onTapped: CrtShader.toggle()
                }
                CCToggle {
                    width: (parent.width - 8 * root.s) / 2; height: parent.height; s: root.s
                    on: false; showOff: false; icon: "󰔛"; label: "Minuteur"
                    onTapped: root.openTimer()
                }
            }

            CCSliderBox {
                width: parent.width; s: root.s
                visible: Brightness.present
                label: "Display"; icon: "󰃟"; value: Brightness.value; accent: Theme.flameGlow
                onMoved: (v) => Brightness.set(v)
            }
            CCSliderBox {
                width: parent.width; s: root.s
                label: "Sound"; icon: root.muted ? "󰝟" : "󰕾"; value: root.vol; accent: Theme.onGlow
                onMoved: (v) => { if (root.sink && root.sink.audio) root.sink.audio.volume = v }
            }

            // Lecteur : pochette floutée en fond, titre, timeline, contrôles
            Rectangle {
                id: mpris
                width: parent.width; height: 132 * root.s
                radius: 18 * root.s; clip: true
                color: Theme.frameBg

                readonly property var player: {
                    var list = Mpris.players.values
                    if (!list || list.length === 0) return null
                    for (var i = 0; i < list.length; i++) if (list[i] && list[i].isPlaying) return list[i]
                    return list[0] || null
                }
                readonly property real pos: player && player.positionSupported ? player.position : 0
                readonly property real len: player && player.length > 0 ? player.length : 0
                readonly property bool hasArt: bgArt.status === Image.Ready
                readonly property color fg: hasArt ? "#ffffff" : Theme.cream

                Timer {
                    interval: 500; repeat: true
                    running: root.active && mpris.player && mpris.player.isPlaying
                    onTriggered: mpris.player.positionChanged()
                }

                Image {
                    id: bgArt
                    anchors.fill: parent
                    source: mpris.player && mpris.player.trackArtUrl ? mpris.player.trackArtUrl : ""
                    fillMode: Image.PreserveAspectCrop; asynchronous: true
                    visible: status === Image.Ready
                    layer.enabled: visible
                    layer.effect: MultiEffect { blurEnabled: true; blur: 0.7; blurMax: 32; brightness: -0.25 }
                }
                Rectangle { anchors.fill: parent; color: Qt.rgba(0, 0, 0, mpris.hasArt ? 0.3 : 0) }

                Column {
                    anchors.fill: parent; anchors.margins: 14 * root.s
                    spacing: 6 * root.s

                    Text {
                        text: mpris.player ? (mpris.player.trackTitle || "Rien en lecture") : "Rien en lecture"
                        color: mpris.fg; font.pixelSize: 14 * root.s; font.family: Theme.font; font.weight: Font.Bold
                        elide: Text.ElideRight; width: parent.width
                    }
                    Text {
                        text: mpris.player ? Theme.joinArtists(mpris.player.trackArtists, mpris.player.trackArtist) : ""
                        color: Qt.alpha(mpris.fg, 0.75); font.pixelSize: 11 * root.s; font.family: Theme.font
                        elide: Text.ElideRight; width: parent.width
                    }
                    Item {
                        width: parent.width; height: 14 * root.s
                        Rectangle {
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width; height: 4 * root.s; radius: 2 * root.s
                            color: Qt.alpha(mpris.fg, 0.25)
                            Rectangle {
                                anchors.left: parent.left; anchors.top: parent.top; anchors.bottom: parent.bottom
                                width: mpris.len > 0 ? parent.width * Math.min(1, mpris.pos / mpris.len) : 0
                                radius: parent.radius; color: mpris.fg
                            }
                        }
                        MouseArea {
                            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                            onClicked: (m) => {
                                var p = mpris.player
                                if (p && p.positionSupported && p.canSeek && mpris.len > 0) p.position = (m.x / width) * mpris.len
                            }
                        }
                    }
                    Item {
                        width: parent.width; height: 24 * root.s
                        Text {
                            anchors.left: parent.left; anchors.verticalCenter: parent.verticalCenter
                            text: root.fmt(mpris.pos); color: Qt.alpha(mpris.fg, 0.75)
                            font.pixelSize: 10 * root.s; font.family: Theme.font; font.features: { "tnum": 1 }
                        }
                        Row {
                            anchors.centerIn: parent; spacing: 20 * root.s
                            Text { text: "󰒮"; color: mpris.fg; font.pixelSize: 16 * root.s; font.family: Theme.font
                                   TapHandler { onTapped: if (mpris.player) mpris.player.previous() } }
                            Text { text: mpris.player && mpris.player.isPlaying ? "󰏤" : "󰐊"; color: mpris.fg; font.pixelSize: 20 * root.s; font.family: Theme.font
                                   TapHandler { onTapped: if (mpris.player) mpris.player.togglePlaying() } }
                            Text { text: "󰒭"; color: mpris.fg; font.pixelSize: 16 * root.s; font.family: Theme.font
                                   TapHandler { onTapped: if (mpris.player) mpris.player.next() } }
                        }
                        Text {
                            anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
                            text: "-" + root.fmt(mpris.len - mpris.pos); color: Qt.alpha(mpris.fg, 0.75)
                            font.pixelSize: 10 * root.s; font.family: Theme.font; font.features: { "tnum": 1 }
                        }
                    }
                }
            }

            Grid {
                width: parent.width; columns: 4; spacing: 8 * root.s
                Repeater {
                    model: [
                        { icon: "󰸉", label: "Fonds",     action: "wallpaper" },
                        { icon: "󰔎", label: "Thème",     action: "theme"     },
                        { icon: "󰅍", label: "Presse-papiers", action: "clipboard" },
                        { icon: "󰕾", label: "Audio",     action: "audio"     },
                        { icon: "󰛖", label: "Polices",   action: "fonts"     },
                        { icon: "󰃭", label: "Calendrier", action: "calendar" },
                        { icon: "󰌾", label: "Verrouiller", action: "lock"    },
                        { icon: "󰐥", label: "Power",     action: "power"     }
                    ]
                    delegate: Rectangle {
                        id: tile
                        required property var modelData
                        width: (parent.width - 24 * root.s) / 4; height: 62 * root.s
                        radius: 14 * root.s
                        color: tileA.containsMouse ? Qt.alpha(Theme.onGlow, 0.16) : Theme.frameBg
                        Behavior on color { ColorAnimation { duration: Motion.fast } }
                        Column {
                            anchors.centerIn: parent; spacing: 5 * root.s
                            Text { anchors.horizontalCenter: parent.horizontalCenter; text: tile.modelData.icon
                                   color: tileA.containsMouse ? Theme.onGlow : Theme.iconDim; font.pixelSize: 19 * root.s; font.family: Theme.font }
                            Text { anchors.horizontalCenter: parent.horizontalCenter; text: tile.modelData.label
                                   color: tileA.containsMouse ? Theme.onGlow : Theme.dim; font.pixelSize: 10 * root.s; font.family: Theme.font }
                        }
                        MouseArea {
                            id: tileA; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                var a = tile.modelData.action
                                if (a === "wallpaper") root.openWallpaper()
                                else if (a === "theme") root.openThemeSwitcher()
                                else if (a === "clipboard") root.openClipboard()
                                else if (a === "audio") root.openAudio()
                                else if (a === "fonts") root.openFonts()
                                else if (a === "calendar") root.openCalendar()
                                else if (a === "power") root.openPower()
                                else if (a === "lock") {
                                    root.requestClose()
                                    Quickshell.execDetached(["hyprctl", "eval", "hl.dispatch(hl.dsp.global(\"quickshell:lockscreen\"))"])
                                }
                            }
                        }
                    }
                }
            }

            Column {
                width: parent.width; spacing: 8 * root.s
                visible: Notifs.groups.length > 0

                Item {
                    width: parent.width; height: 22 * root.s
                    Text { anchors.left: parent.left; anchors.verticalCenter: parent.verticalCenter
                           text: "Notification"; color: Theme.cream; font.pixelSize: 15 * root.s; font.family: Theme.font; font.weight: Font.Bold }
                    Text {
                        anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
                        text: "Tout effacer"; color: clrA.containsMouse ? Theme.vermLit : Theme.dim
                        font.pixelSize: 11 * root.s; font.family: Theme.font
                        MouseArea { id: clrA; anchors.fill: parent; anchors.margins: -4 * root.s; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Notifs.clearAll() }
                    }
                }
                Repeater {
                    model: Notifs.groups.slice(0, 4)
                    delegate: CCNotifRow {
                        required property var modelData
                        width: parent.width; s: root.s
                        appName: modelData.app
                        summary: modelData.newest.summary || ""
                        body: modelData.newest.body || ""
                        onDismissed: Notifs.dismissApp(modelData.app)
                    }
                }
            }
        }
    }
}