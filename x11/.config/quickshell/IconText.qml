import QtQuick
import "colors.js" as C

// a Nerd Font glyph followed by an optional label; extra children (e.g. a MouseArea) cover both
Item {
    property string icon: ""
    property string text: ""
    property color color: C.C_FG
    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    Row {
        id: row
        anchors.verticalCenter: parent.verticalCenter
        spacing: 5
        BarText {
            text: parent.parent.icon
            color: parent.parent.color
            font.family: "Symbols Nerd Font Mono"
            font.pixelSize: 16
        }
        BarText {
            visible: text !== ""
            text: parent.parent.text
            color: parent.parent.color
        }
    }
}
