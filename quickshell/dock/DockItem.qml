import QtQuick
import QtQuick.Effects
import Quickshell
import "../Singletons"

Item {
    id: item
    property real s: 1
    property string iconName: ""
    property string appName: ""
    property bool isOpen: false
    signal clicked()

    width: 46 * s; height: 46 * s

    readonly property bool hov: hH.hovered

    Item {
        id: iconContainer; anchors.centerIn: parent
        width: 36 * item.s; height: 36 * item.s
        scale: item.hov ? 1.18 : 1.0
        Behavior on scale { NumberAnimation { duration: Motion.fast; easing.type: Easing.OutBack } }

        Image {
            id: iImg; anchors.fill: parent
            source: Quickshell.iconPath(item.iconName, true)
            fillMode: Image.PreserveAspectFit; smooth: true; asynchronous: true
            visible: status === Image.Ready && source.length > 0
            layer.enabled: item.hov
            layer.effect: MultiEffect {
                shadowEnabled: true; shadowColor: Qt.rgba(0,0,0,0.35)
                shadowBlur: 0.6; shadowVerticalOffset: 2 * item.s
            }
        }

        Rectangle {
            visible: !iImg.visible; anchors.fill: parent; radius: 10 * item.s
            color: Theme.frameBg; border.width: 1; border.color: Theme.frameBorder
            Text { anchors.centerIn: parent; text: item.appName.length > 0 ? item.appName[0].toUpperCase() : "?"; color: Theme.cream; font.pixelSize: 16 * item.s; font.family: Theme.font; font.weight: Font.Bold }
        }
    }

    Rectangle {
        anchors.bottom: parent.bottom; anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottomMargin: 2 * item.s
        width: 4 * item.s; height: 4 * item.s; radius: 2 * item.s
        color: Theme.vermLit; visible: item.isOpen
    }

    Rectangle {
        id: tip
        anchors.bottom: iconContainer.top; anchors.bottomMargin: 6 * item.s
        anchors.horizontalCenter: parent.horizontalCenter
        visible: item.hov && item.appName.length > 0
        width: tTxt.implicitWidth + 12 * item.s; height: 22 * item.s
        radius: Motion.rSmall * item.s; color: Theme.cardTop
        border.width: 1; border.color: Theme.border
        Text { id: tTxt; anchors.centerIn: parent; text: item.appName; color: Theme.cream; font.pixelSize: 10 * item.s; font.family: Theme.font; font.weight: Font.Medium }
    }

    HoverHandler { id: hH }
    TapHandler { onTapped: item.clicked() }
}