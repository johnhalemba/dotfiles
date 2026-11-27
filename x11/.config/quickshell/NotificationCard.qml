import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Notifications
import "colors.js" as C

Rectangle {
    id: card
    required property var notif
    property bool timed: true          // false inside the history panel
    readonly property bool critical: notif.urgency === NotificationUrgency.Critical
    width: 340
    implicitHeight: col.implicitHeight + 20
    color: C.C_BG_ALT
    border.width: 2
    border.color: critical ? C.C_URGENT : C.C_ACCENT

    // left click dismisses for good, right click only hides the popup (stays in history)
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: mouse => {
            if (mouse.button === Qt.RightButton) Notifs.hide(card.notif);
            else card.notif.dismiss();
        }
    }

    ColumnLayout {
        id: col
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: 10 }
        spacing: 4
        BarText { text: card.notif.appName; color: C.C_MUTED; font.pixelSize: 11 }
        BarText { text: card.notif.summary; font.bold: true; wrapMode: Text.Wrap; Layout.fillWidth: true }
        BarText {
            text: card.notif.body
            visible: text !== ""
            wrapMode: Text.Wrap
            maximumLineCount: 6
            elide: Text.ElideRight
            Layout.fillWidth: true
        }
        Row {
            spacing: 8
            visible: card.notif.actions.length > 0
            Repeater {
                model: card.notif.actions
                Rectangle {
                    id: action
                    required property var modelData
                    width: label.implicitWidth + 16
                    height: 22
                    color: C.C_BG
                    BarText { id: label; anchors.centerIn: parent; text: action.modelData.text }
                    MouseArea { anchors.fill: parent; onClicked: action.modelData.invoke() }
                }
            }
        }
    }

    // popups vanish after the app's timeout (default 5 s); critical ones stay until clicked
    Timer {
        running: card.timed && !card.critical
        interval: {
            const t = card.notif.expireTimeout;
            return t > 0 ? (t < 100 ? t * 1000 : t) : 5000;   // accepts seconds or ms
        }
        onTriggered: Notifs.hide(card.notif)
    }
}
