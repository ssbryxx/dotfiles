import QtQuick
import "../../Singletons"
import "."

PillView {
    id: root
    property real s: 1
    property var notif: null

    Row {
        anchors.fill: parent
        anchors.margins: 8 * root.s
        spacing: 10 * root.s

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: "󰂚"; color: Theme.onGlow; font.pixelSize: 14 * root.s; font.family: Theme.font
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 30 * root.s
            spacing: 1 * root.s

            Text {
                text: root.notif ? (root.notif.summary || "") : ""
                color: Theme.cream; font.pixelSize: 12 * root.s; font.family: Theme.font
                font.weight: Font.Bold; elide: Text.ElideRight; maximumLineCount: 1; width: parent.width
            }
            Text {
                visible: text.length > 0
                text: root.notif ? (root.notif.body || "") : ""
                color: Theme.dim; font.pixelSize: 10 * root.s; font.family: Theme.font
                elide: Text.ElideRight; maximumLineCount: 1; width: parent.width
            }
        }
    }
}