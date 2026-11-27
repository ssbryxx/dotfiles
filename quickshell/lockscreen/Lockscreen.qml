pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Services.Pam
import "../Singletons"

PanelWindow {
    id: root

    property bool active: false
    property string password: ""
    property string error: ""
    property bool authenticating: false

    // 0 → 1 au verrouillage, 1 → 0 au déverrouillage (fondu)
    property real shown: active ? 1 : 0
    Behavior on shown { NumberAnimation { duration: 450; easing.type: Easing.OutCubic } }

    readonly property real s: (height > 0 ? height / 1080 : 1) * Flags.uiScale

    anchors { top: true; left: true; right: true; bottom: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: active ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    WlrLayershell.namespace: "lockscreen"
    color: "transparent"
    visible: active || shown > 0.01
    mask: active ? fullR : emptyR
    Region { id: emptyR }
    Region { id: fullR; width: root.width; height: root.height }

    function lock() {
        password = ""; error = ""; authenticating = false
        active = true
        Qt.callLater(function () { keys.forceActiveFocus() })
    }

    function tryUnlock() {
        if (password.length === 0 || authenticating) return
        authenticating = true; error = ""
        pam.user = Quickshell.env("USER") || ""
        pam.start()
    }

    // ── Fond : le fond d'écran reste visible, assombri ──
    Rectangle { anchors.fill: parent; color: Qt.rgba(0, 0, 0, 0.58 * root.shown) }
    Rectangle { anchors.fill: parent; color: Qt.alpha(Theme.cardBot, 0.22 * root.shown) }

    // ── Grosse heure, translucide et floue : sort de la pill vers le centre ──
    Item {
        id: clockBox
        width: clockCol.implicitWidth; height: clockCol.implicitHeight
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -(1 - root.shown) * 260 * root.s
        opacity: root.shown
        scale: 0.8 + 0.2 * root.shown
        layer.enabled: true
        layer.effect: MultiEffect { blurEnabled: true; blur: 0.1; blurMax: 20 }

        Column {
            id: clockCol
            spacing: 0
            Text {
                id: clockText
                anchors.horizontalCenter: parent.horizontalCenter
                text: Qt.formatTime(new Date(), "HH:mm")
                color: Qt.rgba(1, 1, 1, 0.30)
                font.family: Theme.font; font.weight: Font.Bold
                font.pixelSize: 270 * root.s; font.features: { "tnum": 1 }
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Qt.formatDate(new Date(), "dddd d MMMM")
                color: Qt.rgba(1, 1, 1, 0.32)
                font.family: Theme.font; font.weight: Font.Medium
                font.pixelSize: 32 * root.s; font.capitalization: Font.Capitalize
            }
        }
        Timer {
            interval: 1000; repeat: true; running: root.active
            onTriggered: clockText.text = Qt.formatTime(new Date(), "HH:mm")
        }
    }

    // ── La pill devient le champ du mot de passe (même place que la vraie pill) ──
    Rectangle {
        id: lockPill
        anchors.horizontalCenter: parent.horizontalCenter
        y: 8 * root.s
        height: 58 * root.s
        radius: height / 2
        opacity: root.shown

        readonly property int n: root.password.length
        readonly property real inputW: Math.min(640 * root.s, Math.max(280 * root.s, n * 34 * root.s + 120 * root.s))
        width: root.active ? inputW : 200 * root.s
        Behavior on width { NumberAnimation { duration: 320; easing.type: Easing.OutBack; easing.overshoot: 1.2 } }

        gradient: Gradient {
            GradientStop { position: 0.0; color: Theme.cardTop }
            GradientStop { position: 1.0; color: Theme.cardBot }
        }
        layer.enabled: true
        layer.effect: MultiEffect {
            shadowEnabled: true; shadowColor: "#000000"; shadowOpacity: 0.8
            shadowBlur: 1.0; shadowVerticalOffset: 10 * root.s; shadowScale: 1.03
        }
        transform: Translate { id: shake }

        SequentialAnimation {
            id: shakeAnim
            NumberAnimation { target: shake; property: "x"; to: -16 * root.s; duration: 50 }
            NumberAnimation { target: shake; property: "x"; to: 16 * root.s;  duration: 90 }
            NumberAnimation { target: shake; property: "x"; to: -10 * root.s; duration: 80 }
            NumberAnimation { target: shake; property: "x"; to: 10 * root.s;  duration: 80 }
            NumberAnimation { target: shake; property: "x"; to: 0;            duration: 60 }
        }

                // Indication quand le champ est vide
        Row {
            anchors.centerIn: parent; spacing: 10 * root.s
            opacity: lockPill.n === 0 && !root.authenticating ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 150 } }
            Text { text: "󰌾"; color: Theme.dim; font.pixelSize: 20 * root.s; font.family: Theme.font; anchors.verticalCenter: parent.verticalCenter }
            Text { text: "Mot de passe"; color: Theme.dim; font.pixelSize: 16 * root.s; font.family: Theme.font; anchors.verticalCenter: parent.verticalCenter }
        }

        // Gros points qui "popent" à la frappe
        Item {
            id: dotsClip
            anchors.centerIn: parent
            width: parent.width - 56 * root.s; height: parent.height
            clip: true
            opacity: root.authenticating ? 0.45 : 1
            Behavior on opacity { NumberAnimation { duration: 150 } }

            Row {
                id: dotsRow
                spacing: 16 * root.s
                anchors.verticalCenter: parent.verticalCenter
                x: width <= dotsClip.width ? (dotsClip.width - width) / 2 : dotsClip.width - width
                Behavior on x { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }

                Repeater {
                    model: lockPill.n
                    delegate: Rectangle {
                        width: 18 * root.s; height: width; radius: width / 2
                        color: Theme.bright
                        NumberAnimation on scale { from: 0; to: 1; duration: 280; easing.type: Easing.OutBack; easing.overshoot: 3 }
                    }
                }
            }
        }
    }

    // Message d'erreur sous la pill
    Text {
        anchors.top: lockPill.bottom; anchors.topMargin: 16 * root.s
        anchors.horizontalCenter: parent.horizontalCenter
        text: root.error
        color: Theme.vermLit
        font.pixelSize: 15 * root.s; font.family: Theme.font; font.weight: Font.Medium
        opacity: root.error.length > 0 ? root.shown : 0
        Behavior on opacity { NumberAnimation { duration: 150 } }
    }

    // Capture clavier : pas de TextInput, la pill affiche juste des points
    Item {
        id: keys
        anchors.fill: parent
        focus: root.active
        Keys.onPressed: (e) => {
            e.accepted = true
            if (!root.active || root.authenticating) return
            if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) {
                root.tryUnlock()
            } else if (e.key === Qt.Key_Backspace) {
                root.password = (e.modifiers & Qt.ControlModifier) ? "" : root.password.slice(0, -1)
                root.error = ""
            } else if (e.key === Qt.Key_Escape) {
                root.password = ""; root.error = ""
            } else if (e.text.length > 0 && e.text.charCodeAt(0) >= 32 && !(e.modifiers & Qt.ControlModifier)) {
                root.password += e.text
                root.error = ""
            }
        }
    }

    // PAM : API vérifiée dans la doc 0.3.0 (onPamMessage / onCompleted / pam.start)
    PamContext {
        id: pam
        configDirectory: "/etc/pam.d"
        config: "login"

        onPamMessage: {
            if (responseRequired) respond(root.password)
        }
        onCompleted: (result) => {
            root.authenticating = false
            if (result === PamResult.Success) {
                root.active = false
                root.password = ""
                root.error = ""
            } else {
                root.password = ""
                root.error = "Mot de passe incorrect"
                shakeAnim.restart()
                Qt.callLater(function () { keys.forceActiveFocus() })
            }
        }
        onError: (err) => {
            root.authenticating = false
            root.password = ""
            root.error = "Erreur d'authentification"
        }
    }

    // Même nom que ta commande de terminal (quickshell:lock).
    // Le shortcut "lockscreen" reste celui de shell.qml.
    GlobalShortcut {
        name: "lock"
        onPressed: root.lock()
    }
}