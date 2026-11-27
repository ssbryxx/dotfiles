import QtQuick
import "../../../Singletons"

Rectangle {
    id: root
    property real s: 1
    property bool on: false
    signal toggled()

    width: 44 * s; height: 24 * s; radius: height / 2
    color: on ? Theme.onGlow : Theme.threadBg
    Behavior on color { ColorAnimation { duration: Motion.fast } }

    Rectangle {
        width: 18 * root.s; height: width; radius: width / 2
        anchors.verticalCenter: parent.verticalCenter
        x: root.on ? parent.width - width - 3 * root.s : 3 * root.s
        color: root.on ? Theme.cardTop : Theme.cream
        Behavior on x { NumberAnimation { duration: Motion.fast; easing.type: Easing.OutCubic } }
    }
    MouseArea {
        anchors.fill: parent; anchors.margins: -4 * root.s
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled()
    }
}