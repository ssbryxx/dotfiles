import QtQuick
import Quickshell.Services.Pipewire
import "../../Singletons"
import "."

PillView {
    id: root
    property real s: 1

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property real volume: sink && sink.audio ? Math.max(0, Math.min(1, sink.audio.volume)) : 0
    readonly property bool muted: sink && sink.audio ? sink.audio.muted : false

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
            width: 140 * root.s; height: 4 * root.s; radius: 2 * root.s
            color: Theme.threadBg
            Rectangle {
                width: parent.width * root.volume; height: parent.height; radius: parent.radius
                color: root.muted ? Theme.dim : Theme.vermLit
                Behavior on width { NumberAnimation { duration: Motion.fast } }
            }
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: Math.round(root.volume * 100) + "%"
            color: Theme.cream; font.pixelSize: 11 * root.s; font.family: Theme.font
            font.weight: Font.DemiBold; font.features: { "tnum": 1 }
            width: 32 * root.s; horizontalAlignment: Text.AlignRight
        }
    }
}