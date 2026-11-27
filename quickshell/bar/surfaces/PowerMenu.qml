pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import "../"
import "../../Singletons"

PillSurface {
    id: root
    mTop: 18; mLeft: 18; mRight: 18; mBottom: 18

    property int selected: 0
    property int armed: -1

    readonly property var actions: [
        { label: "Verrouiller",  icon: "󰌾", danger: false },
        { label: "Veille",       icon: "󰤄", danger: false },
        { label: "Déconnexion",  icon: "󰍃", danger: true  },
        { label: "Redémarrer",   icon: "󰜉", danger: true  },
        { label: "Éteindre",     icon: "󰐥", danger: true  }
    ]

    function run(i) {
        if (actions[i].danger && armed !== i) { armed = i; armTimer.restart(); return }
        armed = -1
        root.requestClose()
        switch (i) {
        case 0: Quickshell.execDetached(["hyprctl", "eval", "hl.dispatch(hl.dsp.global(\"quickshell:lockscreen\"))"]); break
        case 1: Quickshell.execDetached(["systemctl", "suspend"]); break
        case 2: Quickshell.execDetached(["sh", "-c", "command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"]); break
        case 3: Quickshell.execDetached(["systemctl", "reboot"]); break
        case 4: Quickshell.execDetached(["systemctl", "poweroff"]); break
        }
    }

    onActiveChanged: {
        selected = 0; armed = -1
        if (active) Qt.callLater(function () { keyCatcher.forceActiveFocus() })
    }

    Timer { id: armTimer; interval: 2500; onTriggered: root.armed = -1 }

    Item {
        id: keyCatcher
        anchors.fill: parent
        Keys.onPressed: (e) => {
            if (e.key === Qt.Key_Left)       root.selected = Math.max(0, root.selected - 1)
            else if (e.key === Qt.Key_Right) root.selected = Math.min(root.actions.length - 1, root.selected + 1)
            else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) root.run(root.selected)
            else { e.accepted = false; return }
            e.accepted = true
        }
    }

    Row {
        anchors.fill: parent
        spacing: 10 * root.s

        Repeater {
            model: root.actions
            delegate: Rectangle {
                id: box
                required property var modelData
                required property int index
                readonly property bool isSel: root.selected === box.index
                readonly property bool isArmed: root.armed === box.index
                readonly property color accent: modelData.danger ? Theme.vermLit : Theme.onGlow

                width: (parent.width - 4 * 10 * root.s) / 5
                height: parent.height
                radius: 22 * root.s
                color: isArmed ? Qt.alpha(Theme.vermLit, 0.3) : (isSel ? Qt.alpha(accent, 0.2) : Theme.frameBg)
                scale: isSel ? 1.04 : 1.0
                Behavior on color { ColorAnimation { duration: Motion.fast } }
                Behavior on scale { NumberAnimation { duration: Motion.fast; easing.type: Easing.OutCubic } }

                Column {
                    anchors.centerIn: parent; spacing: 10 * root.s
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: box.modelData.icon
                        color: box.isSel || box.isArmed ? box.accent : Theme.iconDim
                        font.pixelSize: 32 * root.s; font.family: Theme.font
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: box.isArmed ? "Confirmer ?" : box.modelData.label
                        color: box.isArmed ? Theme.vermLit : (box.isSel ? Theme.cream : Theme.dim)
                        font.pixelSize: 12 * root.s; font.family: Theme.font; font.weight: Font.Bold
                    }
                }
                HoverHandler { onHoveredChanged: if (hovered) root.selected = box.index }
                TapHandler { onTapped: { root.selected = box.index; root.run(box.index) } }
            }
        }
    }
}