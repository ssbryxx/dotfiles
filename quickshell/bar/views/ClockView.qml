import QtQuick
import "../../Singletons"
import "."

PillView {
    id: root
    property real s: 1
    property bool hasMusic: false

    Row {
        anchors.centerIn: parent
        spacing: 8 * root.s

        Item {
            anchors.verticalCenter: parent.verticalCenter
            width: cavaInner.implicitWidth
            height: 18 * root.s
            visible: root.hasMusic && Cava.active
            opacity: visible ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Motion.standard } }

            Row {
                id: cavaInner
                anchors.bottom: parent.bottom
                spacing: 2 * root.s
                Repeater {
                    model: 5
                    Rectangle {
                        required property int index
                        anchors.bottom: cavaInner.bottom
                        width: 3 * root.s
                        height: {
                            var base = 4 * root.s
                            var amp  = 14 * root.s
                            var lvl  = (Cava.levels && Cava.levels.length > index) ? Cava.levels[index] : 0
                            return base + amp * lvl
                        }
                        radius: 1.5 * root.s
                        color: Theme.vermLit
                        opacity: 0.85
                        Behavior on height { NumberAnimation { duration: 80; easing.type: Easing.OutCubic } }
                    }
                }
            }
        }

        Text {
            id: clockText
            anchors.verticalCenter: parent.verticalCenter
            text: Qt.formatTime(new Date(), "HH:mm")
            color: Theme.cream
            font.family: Theme.font
            font.pixelSize: 16 * root.s
            font.weight: Font.DemiBold
            font.features: { "tnum": 1 }
            Timer {
                interval: 1000; running: root.active; repeat: true
                onTriggered: clockText.text = Qt.formatTime(new Date(), "HH:mm")
            }
        }
    }
}