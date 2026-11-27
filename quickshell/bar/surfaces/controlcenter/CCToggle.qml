import QtQuick
import "../../../Singletons"

Rectangle {
    id: root
    property real s: 1
    property bool on: false
    property bool showOff: true
    property string icon: "󰤨"
    property string label: ""
    property string sublabel: ""
    signal tapped()

    radius: 16 * s
    color: on ? Theme.onGlow : Theme.frameBg
    Behavior on color { ColorAnimation { duration: Motion.fast } }

    Item {
        anchors.fill: parent
        anchors.leftMargin: 14 * root.s; anchors.rightMargin: 10 * root.s

        Text {
            id: ic
            anchors.left: parent.left; anchors.verticalCenter: parent.verticalCenter
            text: root.icon
            color: root.on ? Theme.cardTop : Theme.iconDim
            font.pixelSize: 20 * root.s; font.family: Theme.font
        }
        Column {
            anchors.left: ic.right; anchors.leftMargin: 10 * root.s
            anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
            spacing: 1 * root.s
            Text {
                text: root.label
                color: root.on ? Theme.cardTop : Theme.cream
                font.pixelSize: 12 * root.s; font.family: Theme.font; font.weight: Font.Bold
                elide: Text.ElideRight; width: parent.width
            }
            Text {
                visible: root.on && root.sublabel.length > 0
                text: root.sublabel
                color: Qt.alpha(Theme.cardTop, 0.7)
                font.pixelSize: 9 * root.s; font.family: Theme.font
                elide: Text.ElideRight; width: parent.width
            }
            Text {
                visible: !root.on && root.showOff
                text: "OFF"; color: Theme.faint
                font.pixelSize: 9 * root.s; font.family: Theme.font; font.weight: Font.Bold; font.letterSpacing: 1 * root.s
            }
        }
    }
    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.tapped() }
}