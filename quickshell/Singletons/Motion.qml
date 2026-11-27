pragma Singleton
import QtQuick
import Quickshell

Singleton {
    readonly property real mult: Flags.reduceMotion ? 0.35 : 1.0

    readonly property int fast:       Math.round(140 * mult)
    readonly property int standard:   Math.round(300 * mult)
    readonly property int morph:      Math.round(400 * mult)
    readonly property int glide:      Math.round(250 * mult)
    readonly property int easeStandard: Easing.OutCubic
    readonly property int easeMorph:    Easing.BezierSpline
    readonly property var morphCurve:   [0.16, 1, 0.3, 1, 1, 1]
    readonly property real rSmall: 7
    readonly property real rTile:  13
}