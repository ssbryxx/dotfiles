import QtQuick
import "../../../Singletons"

Rectangle {
    id: root
    property real s: 1
    property string appName: ""
    property string summary: ""
    property string body: ""
    signal dismissed()

    height: 58 * s
    radius: 14 * s
    color: Theme.frameBg
    border.width: 1; border.color: Theme.frameBorder

    Row {
        anchors.fill: parent; anchors.margins: 12 * root.s; spacing: 8 * root.s
        Column {
            width: parent.width - 24 * root.s
            spacing: 2 * root.s
            Text {
                text: root.summary.length > 0 ? root.summary : root.appName
                color: Theme.cream; font.pixelSize: 12 * root.s; font.family: Theme.font; font.weight: Font.Bold
                elide: Text.ElideRight; width: parent.width
            }
            Text {
                text: root.body
                color: Theme.dim; font.pixelSize: 11 * root.s; font.family: Theme.font
                elide: Text.ElideRight; width: parent.width
            }
        }
        Text {
            text: "✕"; color: dA.containsMouse ? Theme.vermLit : Theme.faint
            font.pixelSize: 12 * root.s; font.family: Theme.font
            MouseArea { id: dA; anchors.fill: parent; anchors.margins: -4*root.s; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.dismissed() }
        }
    }
}