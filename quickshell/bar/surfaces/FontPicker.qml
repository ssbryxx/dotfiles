pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import "../"
import "../../Singletons"

PillSurface {
    id: root
    mTop: 16; mLeft: 16; mRight: 16; mBottom: 16

    property string query: ""
    readonly property var allFonts: Qt.fontFamilies()
    readonly property string currentFont: FontManager.fontFor(Theme.active)
    readonly property var filtered: {
        var q = query.trim().toLowerCase()
        if (!q.length) return allFonts
        return allFonts.filter(function (f) { return f.toLowerCase().indexOf(q) >= 0 })
    }
    readonly property var sizes: [
        { l: "S", v: 0.9 }, { l: "M", v: 1.0 }, { l: "L", v: 1.1 }, { l: "XL", v: 1.25 }, { l: "XXL", v: 1.4 }
    ]

    onActiveChanged: if (active) { query = ""; search.text = "" }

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
            Text { text: "Polices"; color: Theme.cream; font.pixelSize: 15 * root.s; font.family: Theme.font; font.weight: Font.Bold }
        }
        Text {
            anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
            text: "Thème : " + Theme.t.label
            color: Theme.onGlow; font.pixelSize: 11 * root.s; font.family: Theme.font; font.weight: Font.Bold
        }
    }

    // Taille globale (met à l'échelle toute l'interface)
    Item {
        id: sizeRow
        anchors.top: header.bottom; anchors.topMargin: 10 * root.s
        anchors.left: parent.left; anchors.right: parent.right
        height: 34 * root.s
        Text {
            anchors.left: parent.left; anchors.verticalCenter: parent.verticalCenter
            text: "Taille"; color: Theme.dim; font.pixelSize: 11 * root.s; font.family: Theme.font
        }
        Row {
            anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
            spacing: 6 * root.s
            Repeater {
                model: root.sizes
                delegate: Rectangle {
                    id: sz
                    required property var modelData
                    readonly property bool on: Math.abs(Flags.uiScale - sz.modelData.v) < 0.01
                    width: 44 * root.s; height: 30 * root.s; radius: 15 * root.s
                    color: on ? Qt.alpha(Theme.onGlow, 0.22) : Theme.frameBg
                    Behavior on color { ColorAnimation { duration: Motion.fast } }
                    Text {
                        anchors.centerIn: parent; text: sz.modelData.l
                        color: sz.on ? Theme.onGlow : Theme.dim
                        font.pixelSize: 11 * root.s; font.family: Theme.font; font.weight: Font.Bold
                    }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Flags.uiScale = sz.modelData.v }
                }
            }
        }
    }

    Rectangle {
        id: searchBox
        anchors.top: sizeRow.bottom; anchors.topMargin: 8 * root.s
        anchors.left: parent.left; anchors.right: parent.right
        height: 38 * root.s; radius: 12 * root.s; color: Theme.frameBg
        Item {
            anchors.fill: parent; anchors.leftMargin: 12 * root.s; anchors.rightMargin: 12 * root.s
            Text {
                id: sIc
                anchors.left: parent.left; anchors.verticalCenter: parent.verticalCenter
                text: "󰍉"; color: Theme.faint; font.pixelSize: 14 * root.s; font.family: Theme.font
            }
            TextField {
                id: search
                anchors.left: sIc.right; anchors.leftMargin: 8 * root.s
                anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
                background: null; padding: 0
                color: Theme.cream; font.pixelSize: 13 * root.s; font.family: Theme.font
                placeholderText: "Rechercher une police…"; placeholderTextColor: Theme.faint
                onTextChanged: root.query = text
            }
        }
    }

    Rectangle {
        id: defRow
        anchors.top: searchBox.bottom; anchors.topMargin: 8 * root.s
        anchors.left: parent.left; anchors.right: parent.right
        height: 36 * root.s; radius: 12 * root.s
        color: root.currentFont === "" ? Qt.alpha(Theme.onGlow, 0.18) : (defA.containsMouse ? Theme.frameBg : "transparent")
        Text {
            anchors.left: parent.left; anchors.leftMargin: 14 * root.s; anchors.verticalCenter: parent.verticalCenter
            text: "Par défaut (Rubik)"
            color: root.currentFont === "" ? Theme.onGlow : Theme.cream
            font.pixelSize: 13 * root.s; font.family: Theme.font
        }
        MouseArea { id: defA; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: FontManager.setFont(Theme.active, "") }
    }

    ListView {
        anchors.top: defRow.bottom; anchors.topMargin: 6 * root.s
        anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom
        clip: true; spacing: 2 * root.s
        boundsBehavior: Flickable.StopAtBounds
        model: root.filtered

        delegate: Rectangle {
            id: fr
            required property string modelData
            readonly property bool sel: root.currentFont === fr.modelData
            width: ListView.view.width; height: 38 * root.s; radius: 12 * root.s
            color: sel ? Qt.alpha(Theme.onGlow, 0.18) : (fh.hovered ? Theme.frameBg : "transparent")
            Behavior on color { ColorAnimation { duration: Motion.fast } }
            Text {
                anchors.left: parent.left; anchors.leftMargin: 14 * root.s
                anchors.right: chk.left; anchors.rightMargin: 8 * root.s
                anchors.verticalCenter: parent.verticalCenter
                text: fr.modelData
                color: fr.sel ? Theme.onGlow : Theme.cream
                font.pixelSize: 14 * root.s; font.family: fr.modelData
                elide: Text.ElideRight
            }
            Text {
                id: chk
                anchors.right: parent.right; anchors.rightMargin: 14 * root.s; anchors.verticalCenter: parent.verticalCenter
                visible: fr.sel; text: "✓"; color: Theme.onGlow
                font.pixelSize: 13 * root.s; font.family: Theme.font; font.weight: Font.Bold
            }
            HoverHandler { id: fh }
            TapHandler { onTapped: FontManager.setFont(Theme.active, fr.modelData) }
        }
    }
}