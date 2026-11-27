pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import "../"
import "../../Singletons"

PillSurface {
    id: root
    mTop: 16; mLeft: 16; mRight: 16; mBottom: 16

    readonly property var keys: Object.keys(Theme.themes)
    property int selected: 0
    readonly property int cols: 3
    property var wallpapers: ({})

    function applyAt(i) {
        var id = keys[i]
        if (!id || ThemeManager.applying) return
        ThemeManager.apply(Object.assign({ id: id }, Theme.themes[id]))
    }

    onActiveChanged: {
        if (active) {
            selected = Math.max(0, keys.indexOf(Theme.active))
            wpProc.running = false; wpProc.running = true
            Qt.callLater(function () { keyCatcher.forceActiveFocus() })
        }
    }

    // fond d'écran enregistré pour chaque thème (meta.json)
    Process {
        id: wpProc
        command: ["sh", "-c",
            "for d in \"$HOME\"/.config/themes/*/; do id=$(basename \"$d\"); [ \"$id\" = current ] && continue; " +
            "[ -f \"${d}meta.json\" ] && printf '%s|%s\\n' \"$id\" \"$(tr -d '\\n' < \"${d}meta.json\")\"; done"]
        stdout: StdioCollector {
            onStreamFinished: {
                var m = ({})
                var lines = text.split("\n")
                for (var i = 0; i < lines.length; i++) {
                    var k = lines[i].indexOf("|")
                    if (k < 0) continue
                    try {
                        var d = JSON.parse(lines[i].substring(k + 1))
                        if (d.wallpaperPath && d.wallpaperKind !== "video") m[lines[i].substring(0, k)] = d.wallpaperPath
                    } catch (e) {}
                }
                root.wallpapers = m
            }
        }
    }

    Item {
        id: keyCatcher
        anchors.fill: parent
        Keys.onPressed: (e) => {
            var n = root.keys.length
            if (e.key === Qt.Key_Left)       root.selected = Math.max(0, root.selected - 1)
            else if (e.key === Qt.Key_Right) root.selected = Math.min(n - 1, root.selected + 1)
            else if (e.key === Qt.Key_Up)    root.selected = Math.max(0, root.selected - root.cols)
            else if (e.key === Qt.Key_Down)  root.selected = Math.min(n - 1, root.selected + root.cols)
            else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) root.applyAt(root.selected)
            else { e.accepted = false; return }
            e.accepted = true
        }
    }

    Item {
        id: header
        anchors.top: parent.top; anchors.left: parent.left; anchors.right: parent.right
        height: 30 * root.s
        Row {
            anchors.left: parent.left; anchors.verticalCenter: parent.verticalCenter
            spacing: 10 * root.s
            Text {
                text: "󰅁"; color: backA.containsMouse ? Theme.cream : Theme.iconDim
                font.pixelSize: 16 * root.s; font.family: Theme.font
                MouseArea { id: backA; anchors.fill: parent; anchors.margins: -6 * root.s; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.requestClose() }
            }
            Text { text: "Thème"; color: Theme.cream; font.pixelSize: 15 * root.s; font.family: Theme.font; font.weight: Font.Bold }
        }
        Text {
            anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
            text: ThemeManager.applying ? "Application…" : "← ↑ ↓ → · Entrée"
            color: ThemeManager.applying ? Theme.onGlow : Theme.faint
            font.pixelSize: 10 * root.s; font.family: Theme.font
        }
    }

    Grid {
        anchors.top: header.bottom; anchors.topMargin: 12 * root.s
        anchors.left: parent.left; anchors.right: parent.right
        columns: root.cols; spacing: 10 * root.s

        Repeater {
            model: root.keys
            delegate: ClippingRectangle {
                id: card
                required property string modelData
                required property int index
                readonly property var td: Theme.themes[card.modelData]
                readonly property string wp: root.wallpapers[card.modelData] || ""
                readonly property bool isActive: Theme.active === card.modelData
                readonly property bool isSel: root.selected === card.index

                width: (parent.width - (root.cols - 1) * 10 * root.s) / root.cols
                height: 104 * root.s
                radius: 18 * root.s
                color: td.bg
                scale: isSel ? 1.03 : 1.0
                Behavior on scale { NumberAnimation { duration: Motion.fast; easing.type: Easing.OutCubic } }

                Image {
                    anchors.fill: parent
                    visible: card.wp.length > 0
                    source: card.wp.length > 0 ? "file://" + card.wp : ""
                    sourceSize.width: 360
                    fillMode: Image.PreserveAspectCrop; asynchronous: true
                }
                Rectangle {
                    anchors.fill: parent
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: Qt.rgba(0, 0, 0, 0.05) }
                        GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, 0.8) }
                    }
                }
                Row {
                    anchors.left: parent.left; anchors.top: parent.top; anchors.margins: 9 * root.s
                    spacing: 4 * root.s
                    Repeater {
                        model: [card.td.bg, card.td.accent, card.td.fg]
                        delegate: Rectangle {
                            required property string modelData
                            width: 12 * root.s; height: width; radius: width / 2
                            color: modelData; border.width: 1; border.color: Qt.rgba(1, 1, 1, 0.35)
                        }
                    }
                }
                Text {
                    anchors.right: parent.right; anchors.top: parent.top; anchors.margins: 9 * root.s
                    visible: card.isActive; text: "✓"; color: card.td.accent
                    font.pixelSize: 14 * root.s; font.family: Theme.font; font.weight: Font.Bold
                }
                Text {
                    anchors.left: parent.left; anchors.bottom: parent.bottom; anchors.margins: 10 * root.s
                    text: card.td.label
                    color: "#ffffff"; font.pixelSize: 12 * root.s; font.family: Theme.font; font.weight: Font.Bold
                }
                Rectangle {
                    anchors.fill: parent; radius: card.radius; color: "transparent"
                    border.width: card.isSel ? 3 : 1
                    border.color: card.isSel ? card.td.accent : (card.isActive ? Qt.alpha(card.td.accent, 0.6) : Qt.rgba(1, 1, 1, 0.12))
                    Behavior on border.color { ColorAnimation { duration: Motion.fast } }
                }
                HoverHandler { onHoveredChanged: if (hovered) root.selected = card.index }
                TapHandler { onTapped: { root.selected = card.index; root.applyAt(card.index) } }
            }
        }
    }
}