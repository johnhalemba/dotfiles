import QtQuick
import QtQuick.Layouts
import "colors.js" as C

// label + drag/scroll slider + percentage; value is 0..1
RowLayout {
    id: row
    property string label
    property real value: 0
    property bool muted: false
    signal moved(real v)
    signal labelClicked()

    function set(v) { row.moved(Math.max(0, Math.min(1, v))); }

    spacing: 10
    implicitHeight: 28

    BarText {
        text: row.label
        color: row.muted ? C.C_MUTED : C.C_FG
        Layout.preferredWidth: 64
        MouseArea { anchors.fill: parent; onClicked: row.labelClicked() }
    }

    Rectangle {
        id: track
        Layout.fillWidth: true
        implicitHeight: 20
        radius: 10
        color: C.C_BG
        Rectangle {
            width: Math.max(track.height, track.width * Math.min(1, row.value))
            height: parent.height
            radius: parent.radius
            color: row.muted ? C.C_MUTED : C.C_FG
        }
        MouseArea {
            anchors.fill: parent
            onPressed: mouse => row.set(mouse.x / track.width)
            onPositionChanged: mouse => { if (pressed) row.set(mouse.x / track.width); }
            onWheel: wheel => row.set(row.value + (wheel.angleDelta.y > 0 ? 0.05 : -0.05))
        }
    }

    BarText {
        text: row.muted ? "off" : Math.round(row.value * 100) + "%"
        color: C.C_MUTED
        horizontalAlignment: Text.AlignRight
        Layout.preferredWidth: 40
    }
}
