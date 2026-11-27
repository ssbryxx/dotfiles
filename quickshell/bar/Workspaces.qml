pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell.Hyprland
import "../Singletons"

Item {
    id: ws
    property string screenName: ""
    property real s: 1
    property real gap: 5 * s
    property int hoverIndex: -1

    readonly property string activeName: {
        var mons = Hyprland.monitors.values
        for (var i = 0; i < mons.length; i++)
            if (mons[i].name === screenName)
                return mons[i].activeWorkspace ? mons[i].activeWorkspace.name : ""
        return ""
    }

    readonly property var range: {
        void Hyprland.workspaces.values.length
        var out = [], seen = ({})
        var wss = Hyprland.workspaces.values
        for (var i = 0; i < wss.length; i++) {
            var w = wss[i]
            if (w.id >= 1 && w.monitor && w.monitor.name === screenName && !seen[w.id]) {
                seen[w.id] = true; out.push(w.id)
            }
        }
        var a = parseInt(activeName)
        if (a >= 1 && !seen[a]) out.push(a)
        out.sort(function(x,y) { return x-y })
        return out
    }

    readonly property int activeIndex: range.indexOf(parseInt(activeName))

    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    RowLayout {
        id: row
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        spacing: ws.gap

        Repeater {
            model: ws.range
            delegate: Item {
                id: slot
                required property var modelData
                required property int index
                readonly property string wsName: String(modelData)
                readonly property bool isActive: ws.activeName === wsName

                // Actif = grand carré arrondi, inactif = petit carré
                Layout.preferredWidth:  slot.isActive ? 32 * ws.s : 14 * ws.s
                Layout.preferredHeight: slot.isActive ? 26 * ws.s : 14 * ws.s

                Behavior on Layout.preferredWidth  { NumberAnimation { duration: Motion.standard; easing.type: Easing.OutCubic } }
                Behavior on Layout.preferredHeight { NumberAnimation { duration: Motion.standard; easing.type: Easing.OutCubic } }

                Rectangle {
                    anchors.centerIn: parent
                    width:  parent.width
                    height: parent.height
                    // Carré avec bords arrondis
                    radius: slot.isActive ? 8 * ws.s : 4 * ws.s
                    color:  slot.isActive ? Theme.vermLit
                        : (area.containsMouse ? Qt.alpha(Theme.cream, 0.5) : Qt.alpha(Theme.cream, 0.25))
                    Behavior on width   { NumberAnimation { duration: Motion.standard; easing.type: Easing.OutCubic } }
                    Behavior on height  { NumberAnimation { duration: Motion.standard; easing.type: Easing.OutCubic } }
                    Behavior on color   { ColorAnimation  { duration: Motion.fast } }
                    Behavior on radius  { NumberAnimation { duration: Motion.standard } }

                    // Numéro visible seulement sur l'actif
                    Text {
                        anchors.centerIn: parent
                        visible: slot.isActive
                        text: slot.wsName
                        color: Theme.cardTop
                        font.pixelSize: 11 * ws.s; font.family: Theme.font; font.weight: Font.Bold
                        opacity: slot.isActive ? 1 : 0
                        Behavior on opacity { NumberAnimation { duration: Motion.fast } }
                    }
                }

                MouseArea {
                    id: area
                    anchors.fill: parent
                    anchors.leftMargin: -ws.gap/2; anchors.rightMargin: -ws.gap/2
                    anchors.topMargin: -6*ws.s;    anchors.bottomMargin: -6*ws.s
                    hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                    onClicked: Hyprland.dispatch("workspace " + slot.wsName)
                    onContainsMouseChanged: {
                        if (containsMouse) ws.hoverIndex = slot.index
                        else if (ws.hoverIndex === slot.index) ws.hoverIndex = -1
                    }
                }
            }
        }
    }
}