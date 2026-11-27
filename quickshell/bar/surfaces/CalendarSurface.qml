import QtQuick
import "../"
import "../../Singletons"

PillSurface {
    id: root
    mTop: 16; mLeft: 16; mRight: 16; mBottom: 16

    readonly property var loc: Qt.locale("fr_FR")
    readonly property date today: new Date()
    property int viewYear:  today.getFullYear()
    property int viewMonth: today.getMonth()

    readonly property int offset: { var d = new Date(viewYear, viewMonth, 1).getDay(); return (d + 6) % 7 }
    readonly property int monthLen: new Date(viewYear, viewMonth + 1, 0).getDate()
    readonly property int rows: Math.ceil((offset + monthLen) / 7)

    function shiftMonth(delta) {
        var m = viewMonth + delta; var y = viewYear
        while (m < 0)  { m += 12; y-- }
        while (m > 11) { m -= 12; y++ }
        viewMonth = m; viewYear = y
    }

    Column {
        anchors.fill: parent; spacing: 10 * root.s

        Row {
            width: parent.width
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: root.loc.standaloneMonthName(root.viewMonth, Locale.LongFormat) + " " + root.viewYear
                color: Theme.cream; font.pixelSize: 14 * root.s; font.family: Theme.font; font.weight: Font.Bold
                font.capitalization: Font.Capitalize
            }
            Row {
                anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; spacing: 4 * root.s
                Repeater {
                    model: [-1, 1]
                    Rectangle {
                        required property int modelData
                        width: 24 * root.s; height: 24 * root.s; radius: Motion.rSmall * root.s
                        color: nH.containsMouse ? Theme.frameBg : "transparent"
                        Text { anchors.centerIn: parent; text: modelData < 0 ? "‹" : "›"; color: nH.containsMouse ? Theme.cream : Theme.dim; font.pixelSize: 14 * root.s; font.family: Theme.font }
                        MouseArea { id: nH; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.shiftMonth(modelData) }
                    }
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "✕"; color: cCA.containsMouse ? Theme.cream : Theme.faint; font.pixelSize: 14 * root.s; font.family: Theme.font
                    MouseArea { id: cCA; anchors.fill: parent; anchors.margins: -6*root.s; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.requestClose() }
                }
            }
        }

        Row {
            width: parent.width
            Repeater {
                model: ["Lu", "Ma", "Me", "Je", "Ve", "Sa", "Di"]
                Text {
                    width: parent.width / 7; horizontalAlignment: Text.AlignHCenter
                    text: modelData; color: Theme.faint
                    font.pixelSize: 9 * root.s; font.family: Theme.font; font.weight: Font.Bold
                    font.capitalization: Font.AllUppercase
                }
            }
        }

        Rectangle { width: parent.width; height: 1; color: Theme.hair }

        Grid {
            width: parent.width; columns: 7; rowSpacing: 2 * root.s; columnSpacing: 0

            Repeater {
                model: root.rows * 7
                delegate: Item {
                    id: cell
                    required property int index
                    readonly property int dayNum:   index - root.offset + 1
                    readonly property bool inMonth:  dayNum >= 1 && dayNum <= root.monthLen
                    readonly property bool isToday:  inMonth && dayNum === root.today.getDate() && root.viewMonth === root.today.getMonth() && root.viewYear === root.today.getFullYear()
                    readonly property bool isWeekend: index % 7 >= 5

                    width: parent.width / 7; height: 26 * root.s

                    Rectangle {
                        anchors.centerIn: parent; width: 24 * root.s; height: 24 * root.s; radius: 12 * root.s
                        color: cell.isToday ? Theme.vermLit : (dH.containsMouse && cell.inMonth ? Theme.frameBg : "transparent")
                        Behavior on color { ColorAnimation { duration: Motion.fast } }
                    }
                    Text {
                        anchors.centerIn: parent
                        text: cell.inMonth ? cell.dayNum : ""
                        color: cell.isToday ? Theme.cardTop : (cell.isWeekend ? Theme.subtle : (cell.inMonth ? Theme.cream : "transparent"))
                        font.pixelSize: 11 * root.s; font.family: Theme.font
                        font.weight: cell.isToday ? Font.Bold : Font.Normal
                        font.features: { "tnum": 1 }
                    }
                    MouseArea { id: dH; anchors.fill: parent; hoverEnabled: true; enabled: cell.inMonth; cursorShape: Qt.PointingHandCursor }
                }
            }
        }
    }
}