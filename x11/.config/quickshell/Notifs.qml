pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications

Singleton {
    id: root
    readonly property var history: server.trackedNotifications  // everything not dismissed yet
    property var popups: []           // currently on screen, newest first
    property bool dnd: false          // do not disturb: no popups except critical
    property bool historyOpen: false

    NotificationServer {
        id: server
        keepOnReload: false
        bodySupported: true
        actionsSupported: true
        imageSupported: true
        onNotification: n => {
            n.tracked = true;
            n.closed.connect(() => root.hide(n));
            if (!root.dnd || n.urgency === NotificationUrgency.Critical)
                root.popups = [n, ...root.popups];
        }
    }

    function hide(n) { root.popups = root.popups.filter(p => p !== n); }
    function clearAll() { for (const n of server.trackedNotifications.values.slice()) n.dismiss(); }

    // lets dwm keybinds talk to the shell: quickshell ipc call notifs <function>
    IpcHandler {
        target: "notifs"
        function toggle(): void { root.historyOpen = !root.historyOpen; }
        function dnd(): void { root.dnd = !root.dnd; }
        function clear(): void { root.clearAll(); }
    }
}
