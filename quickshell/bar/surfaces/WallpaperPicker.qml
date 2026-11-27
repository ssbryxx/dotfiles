pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import "../"
import "../../Singletons"

PillSurface {
    id: root
    mTop: 14; mLeft: 14; mRight: 14; mBottom: 14

    property int tab: 0                 // 0 images, 1 vidéos animées
    property string query: ""
    property int sel: 0
    property var videos: []
    readonly property bool locked: ThemeManager.currentWallpaperLocked

    function matches(name) { return query.length === 0 || name.toLowerCase().indexOf(query.toLowerCase()) >= 0 }
    readonly property var images: Walls.entries.filter(function (e) { return root.matches(e.name) })
    readonly property var vids: videos.filter(function (e) { return root.matches(e.name) })
    readonly property var items: tab === 0 ? images : vids

    function activate(i) {
        var it = items[i]
        if (!it || locked) return
        ThemeManager.setWallpaperForCurrentTheme(it.path, tab === 0 ? "image" : "video")
    }
    function move(d) {
        if (items.length === 0) return
        sel = Math.max(0, Math.min(items.length - 1, sel + d))
        list.positionViewAtIndex(sel, ListView.Contain)
    }

    onActiveChanged: {
        if (active) {
            query = ""; search.text = ""; sel = 0
            Walls.refresh(); ThemeManager.refreshMeta(false)
            videoProc.running = false; videoProc.running = true
            Qt.callLater(function () { search.forceActiveFocus() })
        }
    }

    Process {
        id: videoProc
        command: ["sh", "-c",
            "find \"$HOME/Images/Wallpapers\" \"$HOME/Videos\" -maxdepth 2 -type f \\( -iname '*.mp4' -o -iname '*.webm' -o -iname '*.mkv' -o -iname '*.gif' \\) 2>/dev/null | sort"]
        stdout: StdioCollector {
            onStreamFinished: {
                var out = []
                var lines = text.split("\n")
                for (var i = 0; i < lines.length; i++) {
                    var p = lines[i].trim()
                    if (p.length) out.push({ path: p, name: p.substring(p.lastIndexOf("/") + 1) })
                }
                root.videos = out
            }
        }
    }

    Item {
        id: header
        anchors.top: parent.top; anchors.left: parent.left; anchors.right: parent.right
        height: 32 * root.s

        Rectangle {
            id: badge
            anchors.left: parent.left; anchors.verticalCenter: parent.verticalCenter
            height: 28 * root.s; width: badgeRow.implicitWidth + 20 * root.s; radius: height / 2
            color: Qt.alpha(Theme.onGlow, 0.16)
            Row {
                id: badgeRow
                anchors.centerIn: parent; spacing: 7 * root.s
                Rectangle { width: 9 * root.s; height: width; radius: width / 2; color: Theme.onGlow; anchors.verticalCenter: parent.verticalCenter }
                Text { text: Theme.t.label; color: Theme.cream; font.pixelSize: 12 * root.s; font.family: Theme.font; font.weight: Font.Bold; anchors.verticalCenter: parent.verticalCenter }
            }
        }
        Row {
            anchors.left: badge.right; anchors.leftMargin: 12 * root.s; anchors.verticalCenter: parent.verticalCenter
            spacing: 6 * root.s
            Repeater {
                model: ["Images", "Vidéos"]
                delegate: Rectangle {
                    id: tb
                    required property string modelData
                    required property int index
                    height: 28 * root.s; width: tt.implicitWidth + 22 * root.s; radius: height / 2
                    color: root.tab === index ? Qt.alpha(Theme.onGlow, 0.22) : Theme.frameBg
                    Behavior on color { ColorAnimation { duration: Motion.fast } }
                    Text { id: tt; anchors.centerIn: parent; text: tb.modelData
                           color: root.tab === tb.index ? Theme.onGlow : Theme.dim
                           font.pixelSize: 11 * root.s; font.family: Theme.font; font.weight: Font.Bold }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                onClicked: { root.tab = tb.index; root.sel = 0 } }
                }
            }
        }
        Row {
            anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; spacing: 14 * root.s
            Text {
                text: root.locked ? "󰌾" : "󰌿"; color: root.locked ? Theme.vermLit : Theme.iconDim
                font.pixelSize: 16 * root.s; font.family: Theme.font
                MouseArea { anchors.fill: parent; anchors.margins: -6 * root.s; cursorShape: Qt.PointingHandCursor; onClicked: ThemeManager.toggleWallpaperLock() }
            }
            Text {
                text: "󰅁"; color: backA.containsMouse ? Theme.cream : Theme.iconDim
                font.pixelSize: 16 * root.s; font.family: Theme.font
                MouseArea { id: backA; anchors.fill: parent; anchors.margins: -6 * root.s; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.requestClose() }
            }
        }
    }

    // Barre de recherche, sans contour
    Rectangle {
        id: searchBox
        anchors.top: header.bottom; anchors.topMargin: 8 * root.s
        anchors.left: parent.left; anchors.right: parent.right
        height: 36 * root.s; radius: 12 * root.s; color: Theme.frameBg
        Text { id: sIc; anchors.left: parent.left; anchors.leftMargin: 12 * root.s; anchors.verticalCenter: parent.verticalCenter
               text: "󰍉"; color: Theme.faint; font.pixelSize: 14 * root.s; font.family: Theme.font }
        TextField {
            id: search
            anchors.left: sIc.right; anchors.leftMargin: 8 * root.s
            anchors.right: parent.right; anchors.rightMargin: 12 * root.s
            anchors.verticalCenter: parent.verticalCenter
            background: null; padding: 0
            color: Theme.cream; font.pixelSize: 13 * root.s; font.family: Theme.font
            placeholderText: "Rechercher un fond…  (← → Entrée · Tab : images/vidéos)"
            placeholderTextColor: Theme.faint
            onTextChanged: { root.query = text; root.sel = 0 }
            Keys.onPressed: (e) => {
                if (e.key === Qt.Key_Left || e.key === Qt.Key_Up)         { root.move(-1); e.accepted = true }
                else if (e.key === Qt.Key_Right || e.key === Qt.Key_Down) { root.move(1);  e.accepted = true }
                else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) { root.activate(root.sel); e.accepted = true }
                else if (e.key === Qt.Key_Tab) { root.tab = (root.tab + 1) % 2; root.sel = 0; e.accepted = true }
            }
        }
    }

    Item {
        anchors.top: searchBox.bottom; anchors.topMargin: 10 * root.s
        anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom

        ListView {
            id: list
            anchors.fill: parent
            orientation: ListView.Horizontal
            spacing: 10 * root.s; clip: true
            boundsBehavior: Flickable.StopAtBounds
            model: root.items

            delegate: ClippingRectangle {
                id: card
                required property var modelData
                required property int index
                readonly property bool isSel: root.sel === card.index
                readonly property bool isCur: ThemeManager.currentWallpaperPath === card.modelData.path
                    && ThemeManager.currentWallpaperKind === (root.tab === 0 ? "image" : "video")

                width: 196 * root.s; height: list.height
                radius: 16 * root.s; color: Theme.tileBg
                scale: isSel ? 1.03 : 1.0
                Behavior on scale { NumberAnimation { duration: Motion.fast; easing.type: Easing.OutCubic } }

                Image {
                    anchors.fill: parent; visible: root.tab === 0
                    source: root.tab === 0 ? "file://" + card.modelData.path : ""
                    sourceSize.width: 400
                    fillMode: Image.PreserveAspectCrop; asynchronous: true; smooth: true
                }
                Column {
                    anchors.centerIn: parent; spacing: 8 * root.s; width: parent.width - 20 * root.s
                    visible: root.tab === 1
                    Text { anchors.horizontalCenter: parent.horizontalCenter; text: "󰕧"; color: Theme.onGlow; font.pixelSize: 34 * root.s; font.family: Theme.font }
                    Text { anchors.horizontalCenter: parent.horizontalCenter; text: card.modelData.name; color: Theme.cream
                           font.pixelSize: 11 * root.s; font.family: Theme.font; elide: Text.ElideMiddle
                           width: parent.width; horizontalAlignment: Text.AlignHCenter }
                }
                Rectangle { anchors.fill: parent; color: ch.hovered ? Qt.rgba(0, 0, 0, 0.35) : "transparent"
                            Behavior on color { ColorAnimation { duration: Motion.fast } } }
                Rectangle {
                    anchors.fill: parent; radius: card.radius; color: "transparent"
                    border.width: card.isSel ? 2 : (card.isCur ? 2 : 1)
                    border.color: card.isSel ? Theme.bright : (card.isCur ? Theme.onGlow : Qt.alpha(Theme.cream, 0.15))
                }
                HoverHandler { id: ch; onHoveredChanged: if (hovered) root.sel = card.index }
                TapHandler { onTapped: { root.sel = card.index; root.activate(card.index) } }
            }
        }
        MouseArea {
            anchors.fill: list; acceptedButtons: Qt.NoButton
            onWheel: (w) => {
                var d = w.angleDelta.y !== 0 ? w.angleDelta.y : w.angleDelta.x
                list.contentX = Math.max(0, Math.min(list.contentWidth - list.width, list.contentX - d))
            }
        }
        Text {
            anchors.centerIn: parent; visible: root.items.length === 0
            text: root.tab === 1 ? "Aucune vidéo dans ~/Images/Wallpapers ou ~/Videos" : "Aucun résultat"
            color: Theme.faint; font.pixelSize: 12 * root.s; font.family: Theme.font
        }
        Rectangle {
            anchors.fill: parent; visible: root.locked; radius: 16 * root.s; color: Qt.alpha(Theme.cardBot, 0.93)
            Column {
                anchors.centerIn: parent; spacing: 10 * root.s
                Text { anchors.horizontalCenter: parent.horizontalCenter; text: "󰌾"; color: Theme.vermLit; font.pixelSize: 30 * root.s; font.family: Theme.font }
                Text { anchors.horizontalCenter: parent.horizontalCenter; text: "Fond verrouillé pour " + Theme.t.label
                       color: Theme.cream; font.pixelSize: 13 * root.s; font.family: Theme.font; font.weight: Font.Bold }
                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 140 * root.s; height: 34 * root.s; radius: 12 * root.s; color: Qt.alpha(Theme.onGlow, 0.18)
                    Text { anchors.centerIn: parent; text: "Déverrouiller"; color: Theme.onGlow; font.pixelSize: 11 * root.s; font.family: Theme.font; font.weight: Font.Bold }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: ThemeManager.toggleWallpaperLock() }
                }
            }
        }
    }
}