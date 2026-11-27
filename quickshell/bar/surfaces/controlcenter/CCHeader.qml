import QtQuick
import "../../../Singletons"

Item {
    id: root
    property real s: 1
    signal closeRequested()
    signal clockClicked()
    height: 40 * s

    readonly property color battColor: (Battery.charging || Battery.pct >= 100) ? "#4ade80" : (Battery.low ? Theme.vermLit : "#ffffff")

    Row {
        anchors.left: parent.left; anchors.verticalCenter: parent.verticalCenter
        spacing: 14 * root.s

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: "󰅁"; color: backA.containsMouse ? Theme.cream : Theme.iconDim
            font.pixelSize: 17 * root.s; font.family: Theme.font
            MouseArea { id: backA; anchors.fill: parent; anchors.margins: -6 * root.s; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.closeRequested() }
        }

        Row {
            visible: Battery.present
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8 * root.s

            Item {
                anchors.verticalCenter: parent.verticalCenter
                width: 30 * root.s; height: 15 * root.s
                Rectangle { anchors.fill: parent; radius: 4 * root.s; color: "transparent"; border.width: 1.4; border.color: root.battColor }
                Rectangle { anchors.left: parent.right; anchors.leftMargin: 1.5; anchors.verticalCenter: parent.verticalCenter
                            width: 2 * root.s; height: 6 * root.s; radius: 1; color: root.battColor }
                Rectangle {
                    anchors.left: parent.left; anchors.top: parent.top; anchors.bottom: parent.bottom
                    anchors.margins: 2 * root.s
                    width: (parent.width - 4 * root.s) * (Battery.pct / 100)
                    radius: 2 * root.s; color: root.battColor
                    Behavior on width { NumberAnimation { duration: Motion.fast } }
                }
                Text {
                    anchors.centerIn: parent; visible: Battery.charging
                    text: "\uf0e7"; color: "#ffffff"; style: Text.Outline; styleColor: Qt.rgba(0, 0, 0, 0.7)
                    font.pixelSize: 9 * root.s; font.family: Theme.font
                }
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: Battery.pct + "%"
                color: Theme.bright; font.pixelSize: 14 * root.s; font.family: Theme.font; font.weight: Font.Bold
                font.features: { "tnum": 1 }
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                visible: Battery.charging
                text: "Branché"; color: "#4ade80"
                font.pixelSize: 11 * root.s; font.family: Theme.font; font.weight: Font.Medium
            }
        }
    }

    Text {
        id: clock
        anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
        text: Qt.formatTime(new Date(), "HH:mm")
        color: clockA.containsMouse ? Theme.onGlow : Theme.bright
        font.pixelSize: 22 * root.s; font.family: Theme.font; font.weight: Font.Bold; font.features: { "tnum": 1 }
        Timer { interval: 1000; repeat: true; running: root.visible; onTriggered: clock.text = Qt.formatTime(new Date(), "HH:mm") }
        MouseArea { id: clockA; anchors.fill: parent; anchors.margins: -8 * root.s; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.clockClicked() }
    }
}