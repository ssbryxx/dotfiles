import QtQuick
import "../../../Singletons"

Rectangle {
    id: root
    property real s: 1
    visible: Battery.present
    height: 56 * s
    radius: 16 * s
    color: Theme.frameBg

    readonly property color battColor: {
        if (Battery.charging) return "#4ade80"
        if (Battery.low) return Theme.vermLit
        if (Battery.pct >= 100) return "#4ade80"
        return "#ffffff"
    }

    Row {
        anchors.fill: parent; anchors.margins: 14 * root.s; spacing: 12 * root.s

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: Battery.charging ? "󰂄" : (Battery.pct <= 20 ? "󰁻" : "󰁹")
            color: root.battColor; font.pixelSize: 22 * root.s; font.family: Theme.font
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 40 * root.s
            spacing: 4 * root.s

            Text {
                text: Battery.pct + "%" + (Battery.charging ? " · en charge" : "")
                color: Theme.cream; font.pixelSize: 12 * root.s; font.family: Theme.font; font.weight: Font.Bold
            }
            Rectangle {
                width: parent.width; height: 5 * root.s; radius: 2.5 * root.s
                color: Theme.threadBg
                Rectangle {
                    anchors.left: parent.left; anchors.top: parent.top; anchors.bottom: parent.bottom
                    width: parent.width * (Battery.pct / 100)
                    radius: parent.radius; color: root.battColor
                    Behavior on width { NumberAnimation { duration: Motion.fast } }
                }
            }
        }
    }
}