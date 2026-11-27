import QtQuick
import QtQuick.Layouts
import Quickshell
import "colors.js" as C

// password prompt for the polkit agent (Polkit.qml): dims the screen of the selected dwm monitor.
// A PopupWindow, not a PanelWindow: dwm adopts every mapped "quickshell" window as its bar,
// so a managed full-screen window would replace the bar and get its focus taken away
PopupWindow {
    id: win
    required property var bar
    readonly property var flow: Polkit.flow
    readonly property bool onThisScreen: (Dwm.monitors.find(m => m.selected) ?? Dwm.empty).num === bar.mon.num

    anchor.window: bar
    anchor.rect.x: 0
    anchor.rect.y: 0
    implicitWidth: bar.screen.width
    implicitHeight: bar.screen.height
    visible: Polkit.active && onThisScreen
    color: Qt.rgba(0, 0, 0, 0.45)

    function cancel() { if (win.flow) win.flow.cancelAuthenticationRequest(); }
    function submit() {
        if (!win.flow || !win.flow.isResponseRequired || field.text.length === 0) return;
        win.flow.submit(field.text);
        field.clear();
    }

    onVisibleChanged: if (visible) { field.reveal = false; field.clear(); focusRetry.restart(); }
    // the window has to be mapped before it can take focus; retry until it has it
    Timer {
        id: focusRetry
        interval: 50
        repeat: true
        property int tries: 0
        onRunningChanged: if (running) tries = 0
        onTriggered: {
            if (!win.visible || card.Window.active || ++tries > 40) { stop(); field.focusInput(); return; }
            Panels.takeFocus(card);
        }
    }

    // clicks outside the card keep the focus in the password field
    MouseArea { anchors.fill: parent; onClicked: { Panels.takeFocus(card); field.focusInput(); } }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: 400
        height: col.implicitHeight + 32
        radius: 16
        color: C.C_BG
        border.width: 1
        border.color: C.C_BG_ALT
        focus: true
        Keys.onEscapePressed: win.cancel()

        MouseArea { anchors.fill: parent; onClicked: { Panels.takeFocus(card); field.focusInput(); } }

        ColumnLayout {
            id: col
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: 16 }
            spacing: 10

            BarText { text: "Authentication required"; font.bold: true; font.pixelSize: 15 }
            BarText {
                text: win.flow ? win.flow.message : ""
                wrapMode: Text.Wrap
                Layout.fillWidth: true
            }
            BarText {
                visible: text !== ""
                text: !win.flow ? ""
                    : win.flow.supplementaryMessage !== "" ? win.flow.supplementaryMessage
                    : win.flow.failed ? "Wrong password, try again" : ""
                color: win.flow && (win.flow.supplementaryIsError || win.flow.failed) ? C.C_URGENT : C.C_MUTED
                font.pixelSize: 11
                wrapMode: Text.Wrap
                Layout.fillWidth: true
            }
            PasswordField {
                id: field
                Layout.fillWidth: true
                placeholder: win.flow && win.flow.inputPrompt ? win.flow.inputPrompt.replace(/:\s*$/, "") : "Password"
                reveal: win.flow ? win.flow.responseVisible : false
                busy: win.flow ? !win.flow.isResponseRequired : false
                onAccepted: win.submit()
                onCancelled: win.cancel()
            }
            RowLayout {
                Layout.fillWidth: true
                Layout.topMargin: 4
                spacing: 8
                Item { Layout.fillWidth: true }
                DialogButton { label: "Cancel"; onClicked: win.cancel() }
                DialogButton { label: "Authenticate"; primary: true; onClicked: win.submit() }
            }
        }
    }

    component DialogButton: Rectangle {
        id: btn
        property string label
        property bool primary: false
        signal clicked()
        implicitWidth: txt.implicitWidth + 28
        implicitHeight: 30
        radius: 10
        color: primary ? (m.containsMouse ? C.C_12 : C.C_ACCENT) : (m.containsMouse ? C.C_MUTED : C.C_BG_ALT)
        BarText { id: txt; anchors.centerIn: parent; text: btn.label; color: btn.primary ? C.C_BG : C.C_FG; font.bold: btn.primary }
        MouseArea { id: m; anchors.fill: parent; hoverEnabled: true; onClicked: btn.clicked() }
    }
}
