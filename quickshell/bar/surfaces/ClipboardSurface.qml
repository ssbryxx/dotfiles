pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import "../"
import "../../Singletons"

PillSurface {
    id: root
    mTop: 16; mLeft: 16; mRight: 16; mBottom: 16

    onActiveChanged: {
        if (active) {
            Cliphist.query = ""
            searchClip.text = ""
            Cliphist.refresh()
            Qt.callLater(function() { searchClip.forceActiveFocus() })
        }
    }

    Column {
        anchors.fill: parent; spacing: 10 * root.s

        Row {
            width: parent.width; spacing: 10 * root.s

            Rectangle {
                width: parent.width - closeBtn.implicitWidth - 10 * root.s
                height: 36 * root.s; radius: Motion.rSmall * root.s
                color: Theme.frameBg; border.width: 1; border.color: Theme.frameBorder

                Row {
                    anchors.fill: parent; anchors.margins: 10 * root.s; spacing: 8 * root.s
                    Text { anchors.verticalCenter: parent.verticalCenter; text: "󰅍"; color: Theme.faint; font.pixelSize: 14 * root.s; font.family: Theme.font }
                    TextField {
                        id: searchClip; anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 28 * root.s
                        background: null; padding: 0; color: Theme.cream
                        font.pixelSize: 13 * root.s; font.family: Theme.font
                        placeholderText: "Rechercher…"; placeholderTextColor: Theme.faint
                        selectByMouse: true; selectionColor: Theme.vermLit
                        onTextChanged: Cliphist.query = text
                        Keys.onEscapePressed: root.requestClose()
                    }
                }
            }

            Text {
                id: closeBtn; anchors.verticalCenter: parent.verticalCenter
                text: "✕"; color: cA.containsMouse ? Theme.cream : Theme.faint
                font.pixelSize: 15 * root.s; font.family: Theme.font
                MouseArea { id: cA; anchors.fill: parent; anchors.margins: -8*root.s; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.requestClose() }
            }
        }

        // Compteur
        Text {
            text: Cliphist.entries.length + " entrées"
            color: Theme.faint; font.pixelSize: 9 * root.s; font.family: Theme.font
        }

        ListView {
            width: parent.width
            height: parent.height - 56 * root.s
            clip: true; spacing: 2 * root.s
            model: Cliphist.filtered
            boundsBehavior: Flickable.StopAtBounds

            delegate: Rectangle {
                id: clipRow
                required property var modelData
                required property int index
                width: ListView.view.width; height: 40 * root.s
                radius: Motion.rSmall * root.s
                color: rH.hovered ? Qt.alpha(Theme.onGlow, 0.08) : "transparent"
                border.width: rH.hovered ? 1 : 0
                border.color: Qt.alpha(Theme.onGlow, 0.3)
                Behavior on color { ColorAnimation { duration: Motion.fast } }

                Row {
                    anchors.fill: parent
                    anchors.leftMargin: 12 * root.s; anchors.rightMargin: 8 * root.s
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 8 * root.s

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - (rH.hovered ? 28 * root.s : 0)
                        text: clipRow.modelData.preview
                        color: rH.hovered ? Theme.cream : Theme.subtle
                        font.pixelSize: 11 * root.s; font.family: Theme.font
                        elide: Text.ElideRight; maximumLineCount: 1
                        Behavior on color { ColorAnimation { duration: Motion.fast } }
                    }

                    Text {
                        visible: rH.hovered
                        anchors.verticalCenter: parent.verticalCenter
                        text: "✕"
                        color: dA.containsMouse ? Theme.vermLit : Theme.faint
                        font.pixelSize: 10 * root.s; font.family: Theme.font
                        MouseArea {
                            id: dA; anchors.fill: parent; anchors.margins: -4 * root.s
                            hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                            onClicked: Cliphist.remove(clipRow.modelData)
                        }
                    }
                }

                HoverHandler { id: rH }

                // Clic sur la ligne = copie
                TapHandler {
                    onTapped: {
                        Cliphist.copy(clipRow.modelData)
                        root.requestClose()
                    }
                }
            }
        }
    }
}