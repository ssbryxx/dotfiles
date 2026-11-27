pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Io
import "../"
import "controlcenter"
import "../../Singletons"

PillSurface {
    id: root
    mTop: 16; mLeft: 16; mRight: 16; mBottom: 16

    property var paired: []
    property var discovered: []
    property bool powered: false
    property bool scanning: false

    onActiveChanged: {
        if (active) { refresh(); startScan(); autoTimer.start() }
        else { autoTimer.stop(); Quickshell.execDetached(["bluetoothctl", "scan", "off"]); scanning = false }
    }

    function refresh() {
        powerProc.running = false; powerProc.running = true
        listProc.running = false;  listProc.running = true
    }
    function startScan() {
        if (!powered) return
        scanning = true
        scanProc.running = false; scanProc.running = true
    }
    function setPower(on) {
        powered = on
        Quickshell.execDetached(["bluetoothctl", "power", on ? "on" : "off"])
        delayed.restart()
    }
    function act(args) { Quickshell.execDetached(args); delayed.restart() }
    function pairDevice(mac) {
        act(["sh", "-c", "bluetoothctl pair \"$1\" && bluetoothctl trust \"$1\" && bluetoothctl connect \"$1\"", "_", mac])
    }

    Timer { id: autoTimer; interval: 4000; repeat: true; onTriggered: root.refresh() }
    Timer { id: delayed; interval: 1800; onTriggered: { BluetoothStatus.refresh(); root.refresh(); root.startScan() } }

    Process {
        id: powerProc
        command: ["sh", "-c", "bluetoothctl show | grep -q 'Powered: yes' && echo yes || echo no"]
        stdout: StdioCollector { onStreamFinished: root.powered = text.trim() === "yes" }
    }
    Process {
        id: scanProc
        command: ["bluetoothctl", "--timeout", "25", "scan", "on"]
        onExited: root.scanning = false
    }
    Process {
        id: listProc
        command: ["sh", "-c",
            "bluetoothctl devices Paired | while read -r _ mac name; do c=$(bluetoothctl info \"$mac\" | grep -c 'Connected: yes'); echo \"P|$mac|$name|$c\"; done; " +
            "bluetoothctl devices | while read -r _ mac name; do bluetoothctl devices Paired | grep -q \"$mac\" || echo \"D|$mac|$name\"; done"]
        stdout: StdioCollector {
            onStreamFinished: {
                var p = [], d = []
                var lines = text.split("\n")
                for (var i = 0; i < lines.length; i++) {
                    var f = lines[i].trim().split("|")
                    if (f.length < 3) continue
                    if (f[0] === "P") p.push({ mac: f[1], name: f[2] || f[1], connected: f[3] === "1" })
                    else if (f[0] === "D") {
                        // on masque les appareils sans nom (le nom est juste l'adresse MAC)
                        if (f[2].replace(/-/g, ":") === f[1]) continue
                        d.push({ mac: f[1], name: f[2] })
                    }
                }
                p.sort(function (a, b) { return (b.connected - a.connected) })
                root.paired = p
                root.discovered = d
            }
        }
    }

    component DevRow: Rectangle {
        id: dr
        property var dev
        property bool isPaired: false
        width: parent ? parent.width : 0
        height: 52 * root.s
        radius: 14 * root.s
        color: dev && dev.connected ? Qt.alpha(Theme.onGlow, 0.18) : (hov.hovered ? Theme.frameBg : "transparent")
        border.width: dev && dev.connected ? 1 : 0
        border.color: Qt.alpha(Theme.onGlow, 0.45)
        Behavior on color { ColorAnimation { duration: Motion.fast } }

        Item {
            anchors.fill: parent
            anchors.leftMargin: 14 * root.s; anchors.rightMargin: 14 * root.s

            Text {
                id: ic
                anchors.left: parent.left; anchors.verticalCenter: parent.verticalCenter
                text: "󰂯"
                color: dr.dev && dr.dev.connected ? Theme.onGlow : Theme.iconDim
                font.pixelSize: 18 * root.s; font.family: Theme.font
            }
            Column {
                anchors.left: ic.right; anchors.leftMargin: 12 * root.s
                anchors.right: acts.left; anchors.rightMargin: 8 * root.s
                anchors.verticalCenter: parent.verticalCenter
                spacing: 2 * root.s
                Text {
                    text: dr.dev ? dr.dev.name : ""
                    color: dr.dev && dr.dev.connected ? Theme.onGlow : Theme.cream
                    font.pixelSize: 13 * root.s; font.family: Theme.font; font.weight: Font.Medium
                    elide: Text.ElideRight; width: parent.width
                }
                Text {
                    visible: dr.isPaired
                    text: dr.dev && dr.dev.connected ? "Connecté" : "Appairé"
                    color: dr.dev && dr.dev.connected ? Theme.onGlow : Theme.dim
                    font.pixelSize: 10 * root.s; font.family: Theme.font
                }
            }
            Row {
                id: acts
                anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
                spacing: 14 * root.s
                Text {
                    visible: dr.isPaired && dr.dev && !dr.dev.connected
                    text: "Oublier"; color: fgA.containsMouse ? Theme.vermLit : Theme.faint
                    font.pixelSize: 10 * root.s; font.family: Theme.font
                    MouseArea { id: fgA; anchors.fill: parent; anchors.margins: -4 * root.s; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.act(["bluetoothctl", "remove", dr.dev.mac]) }
                }
                Text {
                    text: !dr.isPaired ? "Appairer" : (dr.dev && dr.dev.connected ? "Déconnecter" : "Connecter")
                    color: dr.dev && dr.dev.connected ? Theme.vermLit : Theme.onGlow
                    font.pixelSize: 11 * root.s; font.family: Theme.font; font.weight: Font.Bold
                    MouseArea {
                        anchors.fill: parent; anchors.margins: -4 * root.s; cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (!dr.isPaired) root.pairDevice(dr.dev.mac)
                            else if (dr.dev.connected) root.act(["bluetoothctl", "disconnect", dr.dev.mac])
                            else root.act(["bluetoothctl", "connect", dr.dev.mac])
                        }
                    }
                }
            }
        }
        HoverHandler { id: hov }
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
            Text { text: "Bluetooth"; color: Theme.cream; font.pixelSize: 15 * root.s; font.family: Theme.font; font.weight: Font.Bold }
        }
        Row {
            anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
            spacing: 12 * root.s
            Text {
                text: "󰑐"; color: refA.containsMouse ? Theme.onGlow : Theme.iconDim
                font.pixelSize: 15 * root.s; font.family: Theme.font
                opacity: root.scanning ? 0.5 : 1
                MouseArea { id: refA; anchors.fill: parent; anchors.margins: -6 * root.s; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { root.refresh(); root.startScan() } }
            }
            CCSwitch { s: root.s; on: root.powered; onToggled: root.setPower(!root.powered) }
        }
    }

    Text {
        anchors.centerIn: parent
        visible: !root.powered
        text: "Bluetooth désactivé"; color: Theme.faint
        font.pixelSize: 13 * root.s; font.family: Theme.font
    }

    Flickable {
        anchors.top: header.bottom; anchors.topMargin: 12 * root.s
        anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom
        visible: root.powered
        contentHeight: body.implicitHeight
        clip: true; boundsBehavior: Flickable.StopAtBounds

        Column {
            id: body
            width: parent.width
            spacing: 6 * root.s

            Text {
                visible: root.paired.length > 0
                text: "Appareils appairés"
                color: Theme.faint; font.pixelSize: 10 * root.s; font.family: Theme.font
                font.weight: Font.Bold; font.capitalization: Font.AllUppercase; font.letterSpacing: 1.2 * root.s
            }
            Repeater {
                model: root.paired
                delegate: DevRow { required property var modelData; dev: modelData; isPaired: true }
            }

            Item { width: 1; height: 8 * root.s; visible: root.paired.length > 0 }

            Row {
                spacing: 8 * root.s
                Text {
                    text: "À proximité"
                    color: Theme.faint; font.pixelSize: 10 * root.s; font.family: Theme.font
                    font.weight: Font.Bold; font.capitalization: Font.AllUppercase; font.letterSpacing: 1.2 * root.s
                }
                Text {
                    visible: root.scanning
                    text: "recherche…"; color: Theme.dim
                    font.pixelSize: 10 * root.s; font.family: Theme.font; font.italic: true
                }
            }
            Text {
                visible: root.discovered.length === 0
                text: root.scanning ? "Aucun appareil détecté pour l'instant" : "Aucun appareil à proximité"
                color: Theme.faint; font.pixelSize: 11 * root.s; font.family: Theme.font; font.italic: true
            }
            Repeater {
                model: root.discovered
                delegate: DevRow { required property var modelData; dev: modelData; isPaired: false }
            }
        }
    }
}