import QtQuick
import Quickshell.Services.Pipewire
import Quickshell.Widgets
import Quickshell.Io
import "../Singletons"

Item {
    id: root
    property real s: 1
    property string screenName: ""
    property bool suppressed: false
    property bool flashing: false
    property string kind: "volume"



    readonly property var sink:   Pipewire.defaultAudioSink
    readonly property var source: Pipewire.defaultAudioSource
    readonly property real volume:    sink   && sink.audio   ? Math.max(0, Math.min(1, sink.audio.volume))   : 0
    readonly property bool muted:     sink   && sink.audio   ? sink.audio.muted   : false
    readonly property real micVolume: source && source.audio ? Math.max(0, Math.min(1, source.audio.volume)) : 0
    readonly property bool micMuted:  source && source.audio ? source.audio.muted  : false
    readonly property real brightness: brightnessVal / 100.0
    property int brightnessVal: -1

    readonly property real desiredW: 260 * s
    readonly property real desiredH: 44 * s

    property bool armed: false
    Timer { interval: 1500; running: true; repeat: false; onTriggered: root.armed = true }

    function flash(which) {
        if (!armed || suppressed) return
        kind = which; flashing = true
        kindChanged()
        flashingChanged()
        hideTimer.restart()
    }

    Timer { id: hideTimer; interval: 1800; onTriggered: { root.flashing = false; root.flashingChanged() } }

    PwObjectTracker { objects: [root.sink, root.source].filter(Boolean) }

    Connections {
        target: root.sink && root.sink.audio ? root.sink.audio : null
        function onVolumeChanged() { root.flash("volume") }
        function onMutedChanged()  { root.flash(root.muted ? "mute" : "volume") }
    }

    Connections {
        target: root.source && root.source.audio ? root.source.audio : null
        function onVolumeChanged() { root.flash("mic") }
        function onMutedChanged()  { root.flash(root.micMuted ? "micmute" : "mic") }
    }

    Connections {
        target: Battery; enabled: Battery.present
        function onPctChanged() {
            if (Battery.discharging && (Battery.pct === 30 || Battery.pct === 20 || Battery.pct === 10 || Battery.pct === 5))
                root.flash("battery")
        }
        function onChargingChanged() { if (Battery.charging) root.flash("battery") }
    }

    // Brightness monitor
    Process {
        id: brightProc
        command: ["sh", "-c", "dev=$(ls /sys/class/backlight 2>/dev/null | head -n1); [ -z \"$dev\" ] && exit 0; max=$(cat /sys/class/backlight/$dev/max_brightness); cur=$(cat /sys/class/backlight/$dev/brightness); echo \"$(( cur * 100 / max ))\""]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                var v = parseInt(text.trim())
                if (!isNaN(v) && v !== root.brightnessVal) {
                    var first = root.brightnessVal < 0
                    root.brightnessVal = v
                    if (!first) root.flash("brightness")
                }
            }
        }
    }
    Timer { interval: 500; running: true; repeat: true; onTriggered: brightProc.running = true }

    // Volume
    Item {
        anchors.fill: parent
        opacity: (root.kind === "volume" || root.kind === "mute") ? 1 : 0
        visible: opacity > 0.01
        Behavior on opacity { NumberAnimation { duration: 120 } }
        Row {
            anchors.centerIn: parent; spacing: 12 * root.s
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: root.muted ? "󰝟" : (root.volume > 0.5 ? "󰕾" : (root.volume > 0 ? "󰖀" : "󰕿"))
                color: root.muted ? Theme.vermLit : Theme.iconDim
                font.pixelSize: 16 * root.s; font.family: Theme.font
            }
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 140 * root.s; height: 4 * root.s; radius: 2 * root.s; color: Theme.threadBg
                Rectangle {
                    width: parent.width * root.volume; height: parent.height; radius: parent.radius
                    color: root.muted ? Theme.vermLit : Theme.vermLit
                    Behavior on width { NumberAnimation { duration: Motion.fast } }
                }
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: root.muted ? "Muet" : Math.round(root.volume * 100) + "%"
                color: Theme.cream; font.pixelSize: 11 * root.s; font.family: Theme.font
                font.weight: Font.DemiBold; width: 36 * root.s; horizontalAlignment: Text.AlignRight
            }
        }
    }

    // Micro
    Item {
        anchors.fill: parent
        opacity: (root.kind === "mic" || root.kind === "micmute") ? 1 : 0
        visible: opacity > 0.01
        Behavior on opacity { NumberAnimation { duration: 120 } }
        Row {
            anchors.centerIn: parent; spacing: 12 * root.s
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: root.micMuted ? "󰍭" : "󰍬"
                color: root.micMuted ? Theme.vermLit : Theme.iconDim
                font.pixelSize: 16 * root.s; font.family: Theme.font
            }
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 140 * root.s; height: 4 * root.s; radius: 2 * root.s; color: Theme.threadBg
                Rectangle {
                    width: parent.width * root.micVolume; height: parent.height; radius: parent.radius
                    color: root.micMuted ? Theme.vermLit : Theme.onGlow
                    Behavior on width { NumberAnimation { duration: Motion.fast } }
                }
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: root.micMuted ? "Muet" : Math.round(root.micVolume * 100) + "%"
                color: Theme.cream; font.pixelSize: 11 * root.s; font.family: Theme.font
                font.weight: Font.DemiBold; width: 36 * root.s; horizontalAlignment: Text.AlignRight
            }
        }
    }

    // Brightness
    Item {
        anchors.fill: parent
        opacity: root.kind === "brightness" ? 1 : 0
        visible: opacity > 0.01
        Behavior on opacity { NumberAnimation { duration: 120 } }
        Row {
            anchors.centerIn: parent; spacing: 12 * root.s
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "󰃟"; color: Theme.iconDim
                font.pixelSize: 16 * root.s; font.family: Theme.font
            }
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 140 * root.s; height: 4 * root.s; radius: 2 * root.s; color: Theme.threadBg
                Rectangle {
                    width: parent.width * root.brightness; height: parent.height; radius: parent.radius
                    color: Theme.flameGlow
                    Behavior on width { NumberAnimation { duration: Motion.fast } }
                }
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: root.brightnessVal + "%"
                color: Theme.cream; font.pixelSize: 11 * root.s; font.family: Theme.font
                font.weight: Font.DemiBold; width: 36 * root.s; horizontalAlignment: Text.AlignRight
            }
        }
    }

    // Battery
    Item {
        anchors.fill: parent
        opacity: root.kind === "battery" ? 1 : 0
        visible: opacity > 0.01
        Behavior on opacity { NumberAnimation { duration: 120 } }
        Row {
            anchors.centerIn: parent; spacing: 12 * root.s
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: Battery.charging ? "󰂄" : (Battery.pct <= 10 ? "󰁺" : "󰁻")
                color: Battery.charging ? Theme.flameGlow : (Battery.pct <= 10 ? Theme.vermLit : Theme.iconDim)
                font.pixelSize: 16 * root.s; font.family: Theme.font
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: Battery.charging ? "Charge — " + Battery.pct + "%" : "Batterie faible — " + Battery.pct + "%"
                color: Theme.cream; font.pixelSize: 12 * root.s; font.family: Theme.font; font.weight: Font.DemiBold
            }
        }
    }
}