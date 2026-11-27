pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import "../"
import "../../Singletons"

PillSurface {
    id: root
    mTop: 18; mLeft: 18; mRight: 18; mBottom: 18

    property string mode: "timer"          // "timer" | "stopwatch"
    property int total: 300
    property int remaining: 300
    property bool timerRunning: false
    property int elapsed: 0
    property bool swRunning: false

    readonly property bool running: mode === "timer" ? timerRunning : swRunning
    readonly property int shownSec: mode === "timer" ? remaining : elapsed
    readonly property real frac: mode === "timer" ? (total > 0 ? remaining / total : 0) : (elapsed % 60) / 60

    function fmt(sec) {
        var h = Math.floor(sec / 3600), m = Math.floor((sec % 3600) / 60), s = sec % 60
        var mm = (m < 10 ? "0" : "") + m, ss = (s < 10 ? "0" : "") + s
        return h > 0 ? h + ":" + mm + ":" + ss : mm + ":" + ss
    }
    function setTotal(sec) { total = Math.max(60, sec); remaining = total; timerRunning = false }
    function toggleRun() {
        if (mode === "timer") { if (remaining <= 0) remaining = total; timerRunning = !timerRunning }
        else swRunning = !swRunning
    }
    function reset() {
        if (mode === "timer") { timerRunning = false; remaining = total }
        else { swRunning = false; elapsed = 0 }
    }

    Timer {
        interval: 1000; repeat: true; running: root.timerRunning
        onTriggered: {
            if (root.remaining > 1) root.remaining--
            else {
                root.remaining = 0; root.timerRunning = false
                Quickshell.execDetached(["notify-send", "-a", "Minuteur", "Temps écoulé", "Le minuteur est terminé"])
            }
        }
    }
    Timer { interval: 1000; repeat: true; running: root.swRunning; onTriggered: root.elapsed++ }

    Item {
        id: top
        anchors.top: parent.top; anchors.left: parent.left; anchors.right: parent.right
        height: 30 * root.s
        Row {
            anchors.left: parent.left; anchors.verticalCenter: parent.verticalCenter; spacing: 10 * root.s
            Text {
                text: "󰅁"; color: backA.containsMouse ? Theme.cream : Theme.iconDim
                font.pixelSize: 16 * root.s; font.family: Theme.font
                MouseArea { id: backA; anchors.fill: parent; anchors.margins: -6 * root.s; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.requestClose() }
            }
            Repeater {
                model: [{ id: "timer", label: "Minuteur" }, { id: "stopwatch", label: "Chrono" }]
                delegate: Rectangle {
                    id: tab
                    required property var modelData
                    height: 26 * root.s; width: tl.implicitWidth + 20 * root.s; radius: height / 2
                    color: root.mode === tab.modelData.id ? Qt.alpha(Theme.onGlow, 0.22) : Theme.frameBg
                    Behavior on color { ColorAnimation { duration: Motion.fast } }
                    Text { id: tl; anchors.centerIn: parent; text: tab.modelData.label
                           color: root.mode === tab.modelData.id ? Theme.onGlow : Theme.dim
                           font.pixelSize: 11 * root.s; font.family: Theme.font; font.weight: Font.Bold }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.mode = tab.modelData.id }
                }
            }
        }
    }

    Item {
        id: dial
        anchors.top: top.bottom; anchors.topMargin: 10 * root.s
        anchors.horizontalCenter: parent.horizontalCenter
        width: 170 * root.s; height: width

        Canvas {
            id: ring
            anchors.fill: parent
            property real frac: root.frac
            onFracChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d"); ctx.reset()
                var c = width / 2, r = c - 8 * root.s
                ctx.lineWidth = 8 * root.s; ctx.lineCap = "round"
                ctx.strokeStyle = Theme.threadBg
                ctx.beginPath(); ctx.arc(c, c, r, 0, 2 * Math.PI); ctx.stroke()
                if (frac > 0.002) {
                    ctx.strokeStyle = Theme.onGlow
                    ctx.beginPath(); ctx.arc(c, c, r, -Math.PI / 2, -Math.PI / 2 + 2 * Math.PI * frac); ctx.stroke()
                }
            }
            Connections { target: Theme; function onActiveChanged() { ring.requestPaint() } }
        }
        Text {
            anchors.centerIn: parent
            text: root.fmt(root.shownSec)
            color: Theme.bright; font.pixelSize: 32 * root.s; font.family: Theme.font; font.weight: Font.Bold
            font.features: { "tnum": 1 }
        }
    }

    // Durées rapides + réglage fin (minuteur à l'arrêt)
    Row {
        id: presets
        anchors.top: dial.bottom; anchors.topMargin: 12 * root.s
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 6 * root.s
        visible: root.mode === "timer" && !root.timerRunning
        Repeater {
            model: [{ l: "-1", d: -60 }, { l: "5 min", v: 300 }, { l: "10 min", v: 600 }, { l: "25 min", v: 1500 }, { l: "+1", d: 60 }]
            delegate: Rectangle {
                id: pr
                required property var modelData
                height: 28 * root.s; width: pt.implicitWidth + 18 * root.s; radius: height / 2
                color: pr.modelData.v && root.total === pr.modelData.v ? Qt.alpha(Theme.onGlow, 0.22) : Theme.frameBg
                Text { id: pt; anchors.centerIn: parent; text: pr.modelData.l; color: Theme.cream
                       font.pixelSize: 11 * root.s; font.family: Theme.font }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                            onClicked: root.setTotal(pr.modelData.v ? pr.modelData.v : root.total + pr.modelData.d) }
            }
        }
    }

    Row {
        anchors.bottom: parent.bottom; anchors.horizontalCenter: parent.horizontalCenter
        spacing: 14 * root.s
        Rectangle {
            width: 52 * root.s; height: width; radius: width / 2; color: Theme.frameBg
            Text { anchors.centerIn: parent; text: "󰑙"; color: Theme.iconDim; font.pixelSize: 18 * root.s; font.family: Theme.font }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.reset() }
        }
        Rectangle {
            width: 60 * root.s; height: width; radius: width / 2; color: Qt.alpha(Theme.onGlow, 0.25)
            scale: playA.pressed ? 0.94 : 1.0
            Behavior on scale { NumberAnimation { duration: 90 } }
            Text { anchors.centerIn: parent; text: root.running ? "󰏤" : "󰐊"; color: Theme.onGlow; font.pixelSize: 22 * root.s; font.family: Theme.font }
            MouseArea { id: playA; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.toggleRun() }
        }
    }
}