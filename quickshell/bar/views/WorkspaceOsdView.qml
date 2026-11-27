import QtQuick
import Quickshell.Hyprland
import "../../Singletons"
import "."

PillView {
    id: root
    property real s: 1

    readonly property var populatedWs: {
        var out = ({})
        var clients = Hyprland.toplevels.values
        for (var i = 0; i < clients.length; i++) {
            var c = clients[i]
            if (c && c.workspace) out[c.workspace.id] = true
        }
        return out
    }

    Row {
        anchors.centerIn: parent
        spacing: 8 * root.s

        Repeater {
            model: 5
            Item {
                required property int index
                readonly property bool isActive: Hyprland.focusedWorkspace && (index + 1) === Hyprland.focusedWorkspace.id
                readonly property bool hasWindows: root.populatedWs[index + 1] === true

                width:  isActive ? 40 * root.s : 16 * root.s
                height: 36 * root.s
                Behavior on width { NumberAnimation { duration: Motion.standard; easing.type: Easing.OutCubic } }

                Rectangle {
                    anchors.centerIn: parent
                    width: parent.width
                    height: isActive ? 32 * root.s : 14 * root.s
                    radius: isActive ? 9 * root.s : 5 * root.s
                    color: isActive ? Theme.vermLit : (hasWindows ? Qt.alpha(Theme.cream, 0.45) : Qt.alpha(Theme.cream, 0.18))
                    border.width: isActive ? 0 : 1
                    border.color: Qt.alpha(Theme.cream, 0.25)
                    Behavior on height { NumberAnimation { duration: Motion.standard; easing.type: Easing.OutCubic } }
                    Behavior on color  { ColorAnimation  { duration: Motion.fast } }
                    Behavior on radius { NumberAnimation { duration: Motion.standard } }

                    Text {
                        anchors.centerIn: parent
                        visible: isActive
                        text: index + 1
                        color: Theme.cardTop; font.pixelSize: 13 * root.s; font.family: Theme.font; font.weight: Font.Bold
                    }
                }
            }
        }
    }
}