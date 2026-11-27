import QtQuick
import "../../../Singletons"

Item {
    id: root
    property real s: 1
    property real value: 0    // 0..1
    property string icon: "󰕾"
    property color accent: Theme.onGlow
    signal moved(real v)

    height: 44 * root.s

    Rectangle {
        anchors.fill: parent
        radius: 22 * root.s
        color: Theme.frameBg

        Rectangle {
            anchors.left: parent.left; anchors.top: parent.top; anchors.bottom: parent.bottom
            width: parent.width * root.value
            radius: parent.radius
            color: root.accent
            Behavior on width { NumberAnimation { duration: 40 } }
        }

        Text {
            anchors.left: parent.left; anchors.leftMargin: 14 * root.s
            anchors.verticalCenter: parent.verticalCenter
            text: root.icon
            color: root.value > 0.15 ? Theme.cardTop : Theme.iconDim
            font.pixelSize: 16 * root.s; font.family: Theme.font
        }

        MouseArea {
            anchors.fill: parent
            onPressed: (m) => root.moved(Math.max(0, Math.min(1, m.x / width)))
            onPositionChanged: (m) => { if (pressed) root.moved(Math.max(0, Math.min(1, m.x / width))) }
        }
    }
}