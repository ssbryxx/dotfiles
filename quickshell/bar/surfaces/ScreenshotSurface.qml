import QtQuick
import Quickshell.Io
import "../"
import "../../Singletons"

PillSurface {
    id: root
    mTop: 16; mLeft: 16; mRight: 16; mBottom: 16

    readonly property string screenshotDir: Quickshell.env("HOME") + "/Pictures/Screenshots"

    Column {
        anchors.fill: parent; spacing: 12 * root.s

        Row {
            width: parent.width
            Text {
                text: "󰹑  Screenshot"; color: Theme.cream
                font.pixelSize: 13 * root.s; font.family: Theme.font; font.weight: Font.Bold
                anchors.verticalCenter: parent.verticalCenter
            }
            Text {
                anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
                text: "✕"; color: cSA.containsMouse ? Theme.cream : Theme.faint
                font.pixelSize: 14 * root.s; font.family: Theme.font
                MouseArea { id: cSA; anchors.fill: parent; anchors.margins: -8*root.s; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.requestClose() }
            }
        }

        // Boutons
        Grid {
            width: parent.width; columns: 2; spacing: 8 * root.s

            Repeater {
                model: [
                    { label: "󰩭  Région",    desc: "Sélectionne une zone", cmd: "hyprshot -m region -o " + root.screenshotDir + " --freeze | satty --filename -" },
                    { label: "󰹑  Écran",      desc: "Capture tout l'écran",  cmd: "hyprshot -m output -o " + root.screenshotDir },
                    { label: "󱂬  Fenêtre",   desc: "Fenêtre active",        cmd: "hyprshot -m window -o " + root.screenshotDir + " | satty --filename -" },
                    { label: "󰋩  Clipboard", desc: "Copie dans le presse-papiers", cmd: "hyprshot -m region --clipboard-only" }
                ]
                delegate: Rectangle {
                    required property var modelData
                    width: (parent.width - 8 * root.s) / 2; height: 56 * root.s
                    radius: Motion.rTile * root.s
                    color: sA.containsMouse ? Qt.alpha(Theme.onGlow, 0.12) : Theme.frameBg
                    border.width: 1
                    border.color: sA.containsMouse ? Qt.alpha(Theme.onGlow, 0.4) : Theme.frameBorder
                    Behavior on color { ColorAnimation { duration: Motion.fast } }

                    Column {
                        anchors.centerIn: parent; spacing: 3 * root.s
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: modelData.label
                            color: sA.containsMouse ? Theme.onGlow : Theme.cream
                            font.pixelSize: 12 * root.s; font.family: Theme.font; font.weight: Font.Bold
                        }
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: modelData.desc
                            color: Theme.faint; font.pixelSize: 9 * root.s; font.family: Theme.font
                        }
                    }

                    MouseArea {
                        id: sA; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            root.requestClose()
                            ssProc.command = ["sh", "-c", modelData.cmd]
                            ssProc.running = false; ssProc.running = true
                        }
                    }
                }
            }
        }

        // Timer screenshot
        Rectangle {
            width: parent.width; height: 44 * root.s
            radius: Motion.rSmall * root.s; color: Theme.frameBg
            border.width: 1; border.color: Theme.frameBorder

            Row {
                anchors.centerIn: parent; spacing: 12 * root.s

                Text { text: "⏱  Délai :"; color: Theme.dim; font.pixelSize: 11 * root.s; font.family: Theme.font; anchors.verticalCenter: parent.verticalCenter }

                Repeater {
                    model: [0, 3, 5, 10]
                    Rectangle {
                        required property int modelData
                        width: 36 * root.s; height: 28 * root.s
                        radius: Motion.rSmall * root.s
                        color: delaySelector.selected === modelData ? Qt.alpha(Theme.onGlow, 0.2) : "transparent"
                        border.width: 1
                        border.color: delaySelector.selected === modelData ? Qt.alpha(Theme.onGlow, 0.5) : Theme.frameBorder
                        Text {
                            anchors.centerIn: parent
                            text: modelData === 0 ? "0s" : modelData + "s"
                            color: delaySelector.selected === modelData ? Theme.onGlow : Theme.dim
                            font.pixelSize: 10 * root.s; font.family: Theme.font; font.weight: Font.Bold
                        }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: delaySelector.selected = modelData }
                    }
                }
            }

            QtObject { id: delaySelector; property int selected: 0 }
        }
    }

    Process { id: ssProc; command: ["sh", "-c", "true"] }
}