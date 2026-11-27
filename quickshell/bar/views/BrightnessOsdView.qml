import QtQuick
import "../../Singletons"
import "."

PillView {
    id: root
    property real s: 1
    property int brightnessPct: 100

    Row {
        anchors.centerIn: parent; spacing: 12 * root.s

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: "󰃟"; color: Theme.iconDim; font.pixelSize: 16 * root.s; font.family: Theme.font
        }

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: 140 * root.s; height: 4 * root.s; radius: 2 * root.s
            color: Theme.threadBg
            Rectangle {
                width: parent.width * (root.brightnessPct / 100)
                height: parent.height; radius: parent.radius; color: Theme.flameGlow
                Behavior on width { NumberAnimation { duration: Motion.fast } }
            }
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: root.brightnessPct + "%"
            color: Theme.cream; font.pixelSize: 11 * root.s; font.family: Theme.font
            font.weight: Font.DemiBold; font.features: { "tnum": 1 }
            width: 32 * root.s; horizontalAlignment: Text.AlignRight
        }
    }
}