pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// which drop-down panel is open; only one at a time, on the screen it was opened from
Singleton {
    id: root
    property bool controlOpen: false
    property var screen: Quickshell.screens[0]
    property real closedAt: 0

    // give a popup real X11 keyboard focus. Qt would ask dwm via _NET_ACTIVE_WINDOW, which
    // dwm ignores for unmanaged windows; with the bypass hint Qt calls XSetInputFocus itself
    function takeFocus(item) {
        const w = item.Window.window;
        if (!w) return;
        if (!(w.flags & Qt.X11BypassWindowManagerHint)) w.flags |= Qt.X11BypassWindowManagerHint;
        w.requestActivate();
    }

    function toggleControl(scr) {
        // a click on the bar button may first close the panel (focus loss); don't reopen it right away
        if (!root.controlOpen && Date.now() - root.closedAt < 300) return;
        root.screen = scr ?? Quickshell.screens[0];
        root.controlOpen = !root.controlOpen;
    }

    onControlOpenChanged: {
        if (controlOpen) Notifs.historyOpen = false;
        else root.closedAt = Date.now();
    }
    Connections {
        target: Notifs
        function onHistoryOpenChanged() { if (Notifs.historyOpen) root.controlOpen = false; }
    }

    // quickshell ipc call cc toggle
    IpcHandler {
        target: "cc"
        function toggle(): void { root.toggleControl(null); }
    }
}
