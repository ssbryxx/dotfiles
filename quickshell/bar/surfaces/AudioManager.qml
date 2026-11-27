pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import Quickshell.Services.Pipewire
import "../"
import "../../Singletons"

PillSurface {
    id: root
    mTop: 16; mLeft: 16; mRight: 16; mBottom: 16

    property int tab: 0 // 0 = sorties, 1 = entrées, 2 = apps

    PwObjectTracker {
        objects: Pipewire.nodes.values.filter(function(n) { return n.isSink || n.isSource || (n.isStream && n.audio) })
    }

    readonly property var sinks: Pipewire.nodes.values.filter(function(n) { return n.isSink && n.audio })
    readonly property var sources: Pipewire.nodes.values.filter(function(n) { return n.isSource && n.audio })
    readonly property var streams: Pipewire.nodes.values.filter(function(n) { return n.isStream && n.audio })

    Column {
        anchors.fill: parent; spacing: 10 * root.s

        Row {
            width: parent.width
            Text { text: "󰕾  Audio"; color: Theme.cream; font.pixelSize: 14 * root.s; font.family: Theme.font; font.weight: Font.Bold; anchors.verticalCenter: parent.verticalCenter }
            Text {
                anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
                text: "✕"; color: cA.containsMouse ? Theme.cream : Theme.faint
                font.pixelSize: 15 * root.s; font.family: Theme.font
                MouseArea { id: cA; anchors.fill: parent; anchors.margins: -6*root.s; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.requestClose() }
            }
        }

        Row {
            width: parent.width; spacing: 6 * root.s
            Repeater {
                model: ["Sorties", "Entrées", "Applications"]
                Rectangle {
                    required property string modelData
                    required property int index
                    width: (parent.width - 12 * root.s) / 3; height: 30 * root.s
                    radius: 15 * root.s
                    color: root.tab === index ? Qt.alpha(Theme.onGlow, 0.2) : Theme.frameBg
                    Text {
                        anchors.centerIn: parent; text: parent.modelData
                        color: root.tab === index ? Theme.onGlow : Theme.dim
                        font.pixelSize: 10 * root.s; font.family: Theme.font; font.weight: Font.Bold
                    }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.tab = index }
                }
            }
        }

        ListView {
            width: parent.width; height: parent.height - 78 * root.s
            clip: true; spacing: 6 * root.s
            boundsBehavior: Flickable.StopAtBounds
            model: root.tab === 0 ? root.sinks : (root.tab === 1 ? root.sources : root.streams)

            delegate: Rectangle {
                id: devRow
                required property var modelData
                width: parent.width; height: 64 * root.s
                radius: 14 * root.s; color: Theme.frameBg
                border.width: 1
                border.color: devRow.modelData.isDefault ? Qt.alpha(Theme.onGlow, 0.4) : Theme.frameBorder

                Column {
                    anchors.fill: parent; anchors.margins: 10 * root.s; spacing: 6 * root.s

                    Row {
                        width: parent.width
                        Text {
                            width: parent.width - 20 * root.s
                            text: devRow.modelData.description || devRow.modelData.name || "Périphérique"
                            color: Theme.cream; font.pixelSize: 11 * root.s; font.family: Theme.font; font.weight: Font.Medium
                            elide: Text.ElideRight
                        }
                        Text {
                            visible: devRow.modelData.isDefault
                            text: "✓"; color: Theme.onGlow; font.pixelSize: 11 * root.s; font.family: Theme.font; font.weight: Font.Bold
                        }
                    }

                    Rectangle {
                        width: parent.width; height: 24 * root.s; radius: 12 * root.s
                        color: Theme.threadBg

                        Rectangle {
                            anchors.left: parent.left; anchors.top: parent.top; anchors.bottom: parent.bottom
                            width: parent.width * (devRow.modelData.audio ? devRow.modelData.audio.volume : 0)
                            radius: parent.radius
                            color: Theme.onGlow
                            Behavior on width { NumberAnimation { duration: 60 } }
                        }

                        Text {
                            anchors.left: parent.left; anchors.leftMargin: 8 * root.s
                            anchors.verticalCenter: parent.verticalCenter
                            text: root.tab === 1 ? "󰍬" : "󰕾"
                            color: Theme.cardTop
                            font.pixelSize: 11 * root.s; font.family: Theme.font
                        }

                        MouseArea {
                            anchors.fill: parent
                            onPressed: (m) => { if (devRow.modelData.audio) devRow.modelData.audio.volume = Math.max(0, Math.min(1, m.x / width)) }
                            onPositionChanged: (m) => { if (pressed && devRow.modelData.audio) devRow.modelData.audio.volume = Math.max(0, Math.min(1, m.x / width)) }
                        }
                    }

                    MouseArea {
                        width: parent.width; height: 1
                        onClicked: {
                            if (root.tab === 0) devRow.modelData.audio.defaultSink = true
                            else if (root.tab === 1) devRow.modelData.audio.defaultSource = true
                        }
                    }
                }
            }
        }
    }
}