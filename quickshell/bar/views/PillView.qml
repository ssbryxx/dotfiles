import QtQuick
import "../../Singletons"

Item {
    id: view

    // Le parent (Pill.qml) pilote la visibilité via active
    property bool active: false

    anchors.fill: parent
    opacity: active ? 1 : 0
    visible: opacity > 0.01
    enabled: active

    Behavior on opacity {
        NumberAnimation { duration: Motion.fast; easing.type: Motion.easeStandard }
    }
}