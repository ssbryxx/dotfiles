import QtQuick
import "../../Singletons"
import "."

PillView {
    id: root
    property real s: 1

    property string mode: "timer" // "timer" | "stopwatch"

    // Timer
    property int timerTotalSec: 5 * 60
    property int timerRemainingSec: timerTotalSec
    property bool timerRunning: false

    // Stopwatch
    property int stopwatchElapsedSec: 0
    property bool stopwatchRunning: false

    readonly property int displaySec: mode === "timer" ? timerRemainingSec : stopwatchElapsedSec
    readonly property string displayText: {
        var m = Math.floor(root.displaySec / 60)
        var s2 = root.displaySec % 60
        return (m < 10 ? "0" : "") + m + ":" + (s2 < 10 ? "0" : "") + s2
    }

    signal requestNotify(string title)

    Timer {
        interval: 1000; repeat: true
        running: root.mode === "timer" && root.timerRunning
        onTriggered: {
            if (root.timerRemainingSec > 0) {
                root.timerRemainingSec--
            } else {
                root.timerRunning = false
                root.requestNotify("Timer terminé")
            }
        }
    }

    Timer {
        interval: 1000; repeat: true
        running: root.mode === "stopwatch" && root.stopwatchRunning
        onTriggered: root.stopwatchElapsedSec++
    }

    Row {
        anchors.fill: parent
        anchors.margins: 8 * root.s
        spacing: 10 * root.s

        // Toggle mode
        Column {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 3 * root.s

            Repeater {
                model: ["timer", "stopwatch"]
                Rectangle {
                    required property string modelData
                    width: 20 * root.s; height: 14 * root.s; radius: 4 * root.s
                    color: root.mode === modelData ? Qt.alpha(Theme.onGlow, 0.3) : "transparent"
                    Text {
                        anchors.centerIn: parent
                        text: modelData === "timer" ? "󰄉" : "󱎫"
                        color: root.mode === modelData ? Theme.onGlow : Theme.faint
                        font.pixelSize: 9 * root.s; font.family: Theme.font
                    }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.mode = modelData }
                }
            }
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: root.displayText
            color: Theme.cream; font.pixelSize: 15 * root.s; font.family: Theme.font
            font.weight: Font.Bold; font.features: { "tnum": 1 }
        }

        Row {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 6 * root.s

            Rectangle {
                width: 24 * root.s; height: 24 * root.s; radius: 12 * root.s
                color: Qt.alpha(Theme.onGlow, 0.18)
                Text {
                    anchors.centerIn: parent
                    text: (root.mode === "timer" ? root.timerRunning : root.stopwatchRunning) ? "󰏤" : "󰐊"
                    color: Theme.onGlow; font.pixelSize: 11 * root.s; font.family: Theme.font
                }
                MouseArea {
                    anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (root.mode === "timer") root.timerRunning = !root.timerRunning
                        else root.stopwatchRunning = !root.stopwatchRunning
                    }
                }
            }

            Rectangle {
                width: 24 * root.s; height: 24 * root.s; radius: 12 * root.s
                color: Theme.frameBg
                Text { anchors.centerIn: parent; text: "󰑙"; color: Theme.iconDim; font.pixelSize: 11 * root.s; font.family: Theme.font }
                MouseArea {
                    anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (root.mode === "timer") { root.timerRunning = false; root.timerRemainingSec = root.timerTotalSec }
                        else { root.stopwatchRunning = false; root.stopwatchElapsedSec = 0 }
                    }
                }
            }
        }
    }
}