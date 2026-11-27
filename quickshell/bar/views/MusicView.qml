import QtQuick
import Quickshell.Services.Mpris
import "../../Singletons"
import "."

PillView {
    id: root
    property real s: 1
    property var player: null

    Row {
        anchors.fill: parent
        anchors.margins: 8 * root.s
        spacing: 10 * root.s

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: 26 * root.s; height: 26 * root.s; radius: 8 * root.s
            color: Qt.alpha(Theme.onGlow, 0.15)
            Text {
                anchors.centerIn: parent
                text: root.player && root.player.playbackState === MprisPlaybackState.Playing ? "󰏤" : "󰐊"
                color: Theme.onGlow; font.pixelSize: 14 * root.s; font.family: Theme.font
            }
            MouseArea {
                anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                onClicked: if (root.player) root.player.togglePlaying()
            }
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 90 * root.s
            spacing: 1 * root.s

            Text {
                text: root.player ? (root.player.trackTitle || "Rien en lecture") : "Rien en lecture"
                color: Theme.cream; font.pixelSize: 12 * root.s; font.family: Theme.font
                font.weight: Font.Bold; elide: Text.ElideRight; width: parent.width
            }
            Text {
                text: root.player ? Theme.joinArtists(root.player.trackArtists, root.player.trackArtist) : ""
                color: Theme.dim; font.pixelSize: 10 * root.s; font.family: Theme.font
                elide: Text.ElideRight; width: parent.width
            }
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: "󰒭"; color: Theme.iconDim; font.pixelSize: 16 * root.s; font.family: Theme.font
            TapHandler { onTapped: if (root.player) root.player.next() }
        }
    }
}