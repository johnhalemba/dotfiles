import QtQuick
import "colors.js" as C

// themed password input: Enter submits, Esc cancels, "show" reveals the text
Rectangle {
    id: field
    property alias text: input.text
    property string placeholder: "Password"
    property bool reveal: false
    property bool busy: false
    signal accepted(string value)
    signal cancelled()
    function focusInput() { input.forceActiveFocus(); }
    function clear() { input.text = ""; }

    implicitHeight: 30
    radius: 8
    color: C.C_BG
    border.width: 1
    border.color: input.activeFocus ? C.C_ACCENT : C.C_MUTED

    TextInput {
        id: input
        anchors { left: parent.left; right: eye.left; verticalCenter: parent.verticalCenter; leftMargin: 10; rightMargin: 8 }
        color: C.C_FG
        font.family: "JetBrains Mono"
        font.pixelSize: 13
        echoMode: field.reveal ? TextInput.Normal : TextInput.Password
        passwordCharacter: "•"
        selectByMouse: true
        selectionColor: C.C_ACCENT
        selectedTextColor: C.C_BG
        clip: true
        readOnly: field.busy
        onAccepted: if (text.length > 0 && !field.busy) field.accepted(text)
        Keys.onEscapePressed: field.cancelled()   // accepted here, so the panel's Esc doesn't fire
    }
    BarText {
        anchors.fill: input
        visible: input.text.length === 0
        text: field.busy ? "connecting…" : field.placeholder
        color: C.C_MUTED
    }
    BarText {
        id: eye
        anchors { right: parent.right; verticalCenter: parent.verticalCenter; rightMargin: 10 }
        text: field.reveal ? "hide" : "show"
        color: eyeMouse.containsMouse ? C.C_FG : C.C_MUTED
        font.pixelSize: 11
        MouseArea {
            id: eyeMouse
            anchors.fill: parent
            anchors.margins: -4
            hoverEnabled: true
            onClicked: { field.reveal = !field.reveal; input.forceActiveFocus(); }
        }
    }
}
