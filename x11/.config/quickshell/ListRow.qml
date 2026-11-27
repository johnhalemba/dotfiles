import QtQuick
import QtQuick.Layouts
import "colors.js" as C

// one entry in an expanded list (network, device, output)
Rectangle {
    id: entry
    property string text
    property string detail
    property bool current: false
    signal clicked()
    signal rightClicked()

    Layout.fillWidth: true
    implicitHeight: 28
    radius: 8
    color: mouse.containsMouse ? C.C_BG : "transparent"

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: m => m.button === Qt.RightButton ? entry.rightClicked() : entry.clicked()
    }
    BarText {
        anchors { left: parent.left; right: det.left; verticalCenter: parent.verticalCenter; leftMargin: 8; rightMargin: 8 }
        text: (entry.current ? "✓ " : "  ") + entry.text
        color: entry.current ? C.C_ACCENT : C.C_FG
        font.bold: entry.current
        elide: Text.ElideRight
    }
    BarText {
        id: det
        anchors { right: parent.right; verticalCenter: parent.verticalCenter; rightMargin: 8 }
        text: entry.detail
        color: C.C_MUTED
        font.pixelSize: 11
    }
}
