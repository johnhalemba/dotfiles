import QtQuick
import QtQuick.Layouts
import "colors.js" as C

// a control center toggle: click the body to switch, the › on the right opens its list
Rectangle {
    id: tile
    property string title
    property string subtitle
    property bool active
    property bool expandable: false
    property bool expanded: false
    signal toggled()
    signal expandClicked()

    readonly property color fg: active ? C.C_BG : C.C_FG
    implicitHeight: 54
    radius: 12
    color: active ? C.C_ACCENT : C.C_BG_ALT

    MouseArea { anchors.fill: parent; onClicked: tile.toggled() }

    ColumnLayout {
        anchors { left: parent.left; right: arrow.left; verticalCenter: parent.verticalCenter; leftMargin: 12 }
        spacing: 1
        BarText { text: tile.title; color: tile.fg; font.bold: true; elide: Text.ElideRight; Layout.fillWidth: true }
        BarText {
            text: tile.subtitle
            color: tile.fg
            opacity: 0.75
            font.pixelSize: 11
            elide: Text.ElideRight
            Layout.fillWidth: true
        }
    }

    Rectangle {
        id: arrow
        visible: tile.expandable
        anchors { right: parent.right; top: parent.top; bottom: parent.bottom; margins: 6 }
        width: tile.expandable ? 26 : 0
        radius: 8
        color: tile.expanded ? Qt.rgba(0, 0, 0, 0.2) : "transparent"
        BarText { anchors.centerIn: parent; text: tile.expanded ? "▾" : "›"; color: tile.fg; font.pixelSize: 15 }
        MouseArea { anchors.fill: parent; onClicked: tile.expandClicked() }
    }
}
