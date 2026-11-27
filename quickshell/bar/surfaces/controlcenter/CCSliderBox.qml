import QtQuick
import "../../../Singletons"

Rectangle {
    id: root
    property real s: 1
    property string label: ""
    property string icon: "󰕾"
    property real value: 0
    property color accent: Theme.onGlow
    signal moved(real v)

    height: 88 * s
    radius: 18 * s
    color: Theme.frameBg

    Column {
        anchors.fill: parent; anchors.margins: 12 * root.s
        spacing: 8 * root.s
        Text { text: root.label; color: Theme.cream; font.pixelSize: 12 * root.s; font.family: Theme.font; font.weight: Font.Bold }
        CCSlider {
            width: parent.width; height: 34 * root.s; s: root.s
            value: root.value; icon: root.icon; accent: root.accent
            onMoved: (v) => root.moved(v)
        }
    }
}