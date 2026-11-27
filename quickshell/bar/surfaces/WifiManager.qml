pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import "../"
import "controlcenter"
import "../../Singletons"

PillSurface {
    id: root
    mTop: 16; mLeft: 16; mRight: 16; mBottom: 16

    property var networks: []
    property var known: ({})
    property bool radioOn: true
    property bool scanning: false
    property string connecting: ""
    property bool connectingKnown: false
    property string askFor: ""
    property string passwordInput: ""
    property string errorMsg: ""

    // nmcli -t échappe ":" en "\:" dans les valeurs
    function parse(line) {
        return line.replace(/\\:/g, "\u0001").split(":").map(function (f) { return f.replace(/\u0001/g, ":") })
    }
    function signalIcon(p) { return p > 75 ? "󰤨" : (p > 50 ? "󰤥" : (p > 25 ? "󰤢" : "󰤟")) }

    function refresh() {
        scanning = true
        radioProc.running = false; radioProc.running = true
        knownProc.running = false; knownProc.running = true
    }

    onActiveChanged: {
        if (active) { askFor = ""; errorMsg = ""; refresh(); autoTimer.start() }
        else autoTimer.stop()
    }

    function startConnect(cmd, ssid, wasKnown) {
        connecting = ssid; connectingKnown = wasKnown
        connectProc.command = cmd
        connectProc.running = false; connectProc.running = true
    }
    function connectNet(n) {
        errorMsg = ""
        if (n.known) startConnect(["nmcli", "connection", "up", "id", n.ssid], n.ssid, true)
        else if (n.secured) { askFor = n.ssid; passwordInput = "" }
        else startConnect(["nmcli", "device", "wifi", "connect", n.ssid], n.ssid, false)
    }
    function submitPassword(ssid) {
        if (passwordInput.length === 0) return
        var cmd = known[ssid]
            ? ["sh", "-c", "nmcli connection delete id \"$1\" >/dev/null 2>&1; nmcli device wifi connect \"$1\" password \"$2\"", "_", ssid, passwordInput]
            : ["nmcli", "device", "wifi", "connect", ssid, "password", passwordInput]
        startConnect(cmd, ssid, false)
        askFor = ""; passwordInput = ""
    }
    function forget(ssid) {
        Quickshell.execDetached(["nmcli", "connection", "delete", "id", ssid])
        delayed.restart()
    }
    function disconnectWifi() {
        Quickshell.execDetached(["sh", "-c", "nmcli -t -f DEVICE,TYPE device | awk -F: '$2==\"wifi\"{print $1; exit}' | xargs -r nmcli device disconnect"])
        delayed.restart()
    }

    Timer { id: autoTimer; interval: 8000; repeat: true; onTriggered: root.refresh() }
    Timer { id: delayed; interval: 1500; onTriggered: { WifiStatus.refresh(); root.refresh() } }

    Process {
        id: radioProc
        command: ["nmcli", "radio", "wifi"]
        stdout: StdioCollector { onStreamFinished: root.radioOn = text.trim() === "enabled" }
    }
    Process {
        id: knownProc
        command: ["nmcli", "-t", "-f", "NAME,TYPE", "connection", "show"]
        stdout: StdioCollector {
            onStreamFinished: {
                var k = ({})
                var lines = text.split("\n")
                for (var i = 0; i < lines.length; i++) {
                    if (!lines[i].length) continue
                    var f = root.parse(lines[i])
                    if (f.length >= 2 && /wireless|wifi/.test(f[1])) k[f[0]] = true
                }
                root.known = k
                scanProc.running = false; scanProc.running = true
            }
        }
    }
    Process {
        id: scanProc
        command: ["sh", "-c", "nmcli device wifi rescan >/dev/null 2>&1; nmcli -t -f SSID,SIGNAL,SECURITY,IN-USE device wifi list"]
        stdout: StdioCollector {
            onStreamFinished: {
                var by = ({})
                var lines = text.split("\n")
                for (var i = 0; i < lines.length; i++) {
                    if (!lines[i].length) continue
                    var f = root.parse(lines[i])
                    if (f.length < 4 || !f[0].length) continue
                    var sig = parseInt(f[1]) || 0
                    var cur = by[f[0]]
                    if (!cur) by[f[0]] = { ssid: f[0], signal: sig, secured: f[2].length > 0 && f[2] !== "--", inUse: f[3] === "*", known: root.known[f[0]] === true }
                    else { cur.signal = Math.max(cur.signal, sig); cur.inUse = cur.inUse || f[3] === "*" }
                }
                var out = Object.keys(by).map(function (k) { return by[k] })
                out.sort(function (a, b) { return (b.inUse - a.inUse) || (b.known - a.known) || (b.signal - a.signal) })
                root.networks = out
            }
        }
        onExited: root.scanning = false
    }
    Process {
        id: connectProc
        command: ["true"]
        onExited: (code) => {
            var ssid = root.connecting
            root.connecting = ""
            if (code !== 0) {
                root.errorMsg = "Connexion à « " + ssid + " » échouée"
                if (root.connectingKnown) { root.askFor = ssid; root.passwordInput = "" }
            }
            WifiStatus.refresh()
            root.refresh()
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
            Text { text: "Wi-Fi"; color: Theme.cream; font.pixelSize: 15 * root.s; font.family: Theme.font; font.weight: Font.Bold }
        }
        Row {
            anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
            spacing: 12 * root.s
            Text {
                text: "󰑐"; color: refA.containsMouse ? Theme.onGlow : Theme.iconDim
                font.pixelSize: 15 * root.s; font.family: Theme.font
                opacity: root.scanning ? 0.5 : 1
                MouseArea { id: refA; anchors.fill: parent; anchors.margins: -6 * root.s; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.refresh() }
            }
            CCSwitch {
                s: root.s; on: root.radioOn
                onToggled: {
                    root.radioOn = !root.radioOn
                    Quickshell.execDetached(["nmcli", "radio", "wifi", root.radioOn ? "on" : "off"])
                    delayed.restart()
                }
            }
        }
    }

    Text {
        id: errText
        anchors.top: header.bottom; anchors.topMargin: visible ? 6 * root.s : 0
        anchors.left: parent.left
        visible: root.errorMsg.length > 0
        height: visible ? implicitHeight : 0
        text: root.errorMsg; color: Theme.vermLit
        font.pixelSize: 11 * root.s; font.family: Theme.font
    }

    Text {
        anchors.centerIn: parent
        visible: !root.radioOn
        text: "Wi-Fi désactivé"; color: Theme.faint
        font.pixelSize: 13 * root.s; font.family: Theme.font
    }

    ListView {
        id: list
        anchors.top: errText.bottom; anchors.topMargin: 10 * root.s
        anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom
        visible: root.radioOn
        clip: true; spacing: 6 * root.s
        boundsBehavior: Flickable.StopAtBounds
        model: root.networks

        delegate: Column {
            id: item
            required property var modelData
            width: list.width
            spacing: 4 * root.s
            readonly property bool asking: root.askFor === item.modelData.ssid

            Rectangle {
                width: parent.width; height: 52 * root.s
                radius: 14 * root.s
                color: item.modelData.inUse ? Qt.alpha(Theme.onGlow, 0.18) : (rowHover.hovered ? Theme.frameBg : "transparent")
                border.width: item.modelData.inUse ? 1 : 0
                border.color: Qt.alpha(Theme.onGlow, 0.45)
                Behavior on color { ColorAnimation { duration: Motion.fast } }

                Item {
                    anchors.fill: parent
                    anchors.leftMargin: 14 * root.s; anchors.rightMargin: 14 * root.s

                    Text {
                        id: ic
                        anchors.left: parent.left; anchors.verticalCenter: parent.verticalCenter
                        text: root.signalIcon(item.modelData.signal)
                        color: item.modelData.inUse ? Theme.onGlow : Theme.iconDim
                        font.pixelSize: 18 * root.s; font.family: Theme.font
                    }
                    Column {
                        anchors.left: ic.right; anchors.leftMargin: 12 * root.s
                        anchors.right: acts.left; anchors.rightMargin: 8 * root.s
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 2 * root.s
                        Row {
                            spacing: 6 * root.s
                            Text {
                                text: item.modelData.ssid
                                color: item.modelData.inUse ? Theme.onGlow : Theme.cream
                                font.pixelSize: 13 * root.s; font.family: Theme.font; font.weight: Font.Medium
                                elide: Text.ElideRight; width: Math.min(implicitWidth, 170 * root.s)
                            }
                            Text {
                                visible: item.modelData.secured
                                text: "󰌾"; color: Theme.faint
                                font.pixelSize: 10 * root.s; font.family: Theme.font
                                anchors.verticalCenter: parent.verticalCenter
                            }
                        }
                        Text {
                            text: root.connecting === item.modelData.ssid ? "Connexion…"
                                : (item.modelData.inUse ? "Connecté" : (item.modelData.known ? "Enregistré" : ""))
                            visible: text.length > 0
                            color: item.modelData.inUse ? Theme.onGlow : Theme.dim
                            font.pixelSize: 10 * root.s; font.family: Theme.font
                        }
                    }
                    Row {
                        id: acts
                        anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
                        spacing: 14 * root.s
                        Text {
                            visible: item.modelData.known && !item.modelData.inUse
                            text: "Oublier"; color: fgA.containsMouse ? Theme.vermLit : Theme.faint
                            font.pixelSize: 10 * root.s; font.family: Theme.font
                            MouseArea { id: fgA; anchors.fill: parent; anchors.margins: -4 * root.s; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.forget(item.modelData.ssid) }
                        }
                        Text {
                            text: item.modelData.inUse ? "Déconnecter" : "Connecter"
                            color: item.modelData.inUse ? Theme.vermLit : Theme.onGlow
                            font.pixelSize: 11 * root.s; font.family: Theme.font; font.weight: Font.Bold
                            MouseArea {
                                anchors.fill: parent; anchors.margins: -4 * root.s; cursorShape: Qt.PointingHandCursor
                                onClicked: item.modelData.inUse ? root.disconnectWifi() : root.connectNet(item.modelData)
                            }
                        }
                    }
                }
                HoverHandler { id: rowHover }
            }

            Rectangle {
                width: parent.width
                height: item.asking ? 50 * root.s : 0
                visible: height > 1
                clip: true
                radius: 12 * root.s; color: Theme.frameBg
                Behavior on height { NumberAnimation { duration: Motion.standard; easing.type: Easing.OutCubic } }

                TextField {
                    id: pw
                    anchors.left: parent.left; anchors.right: okBtn.left
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.leftMargin: 12 * root.s; anchors.rightMargin: 8 * root.s
                    background: null; padding: 0
                    color: Theme.cream
                    font.pixelSize: 13 * root.s; font.family: Theme.font
                    placeholderText: "Mot de passe"; placeholderTextColor: Theme.faint
                    echoMode: TextInput.Password
                    onTextChanged: root.passwordInput = text
                    Keys.onReturnPressed: root.submitPassword(item.modelData.ssid)
                    Keys.onEscapePressed: root.askFor = ""
                    onVisibleChanged: if (visible) { text = ""; forceActiveFocus() }
                }
                Rectangle {
                    id: okBtn
                    anchors.right: parent.right; anchors.rightMargin: 8 * root.s
                    anchors.verticalCenter: parent.verticalCenter
                    width: 60 * root.s; height: 32 * root.s; radius: 10 * root.s
                    color: Qt.alpha(Theme.onGlow, 0.22)
                    Text { anchors.centerIn: parent; text: "OK"; color: Theme.onGlow; font.pixelSize: 11 * root.s; font.family: Theme.font; font.weight: Font.Bold }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.submitPassword(item.modelData.ssid) }
                }
            }
        }
    }
}