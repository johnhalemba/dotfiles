pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    // one entry per dwm monitor: {num, x, y, selected, tags: {selected, occupied, urgent}, layout, title}
    property var monitors: []
    readonly property var empty: ({ num: 0, selected: true, tags: { selected: 1, occupied: 0, urgent: 0 }, layout: "", title: "" })

    // the dwm monitor shown on this screen (matched by position)
    function monitorFor(scr) {
        return monitors.find(m => scr && m.x === scr.x && m.y === scr.y) ?? monitors[0] ?? empty;
    }

    // run a dwm command on the monitor `mon`; focuses it first if needed
    function run(mon, cmd, arg) {
        const sel = monitors.find(m => m.selected) ?? mon;
        const steps = mon.num - sel.num;
        const focus = Array(Math.abs(steps)).fill("dwm-msg run_command focusmon " + Math.sign(steps));
        Quickshell.execDetached(["sh", "-c", [...focus, "dwm-msg run_command " + cmd + " " + arg].join("; ")]);
    }

    Process {
        id: feed
        command: [Quickshell.env("HOME") + "/.local/bin/dwm-bar-feed"]   // dwm autostart PATH lacks ~/.local/bin
        running: true
        stdout: SplitParser {
            onRead: data => {
                try {
                    root.monitors = JSON.parse(data);
                } catch (e) {
                    console.warn("dwm-bar-feed:", data);
                }
            }
        }
        onExited: restart.start()   // dwm restarted: reconnect after 1 s
    }
    Timer { id: restart; interval: 1000; onTriggered: feed.running = true }
}
