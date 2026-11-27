import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import Quickshell.Services.SystemTray
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import "colors.js" as C

PanelWindow {
    id: bar
    anchors { top: true; left: true; right: true }
    implicitHeight: 28
    color: C.C_BG

    // dwm state of the monitor this bar is on
    readonly property var mon: Dwm.monitorFor(bar.screen)

    // keeps the default sink's volume and mute values live
    PwObjectTracker { objects: [ Pipewire.defaultAudioSink ] }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 4
        anchors.rightMargin: 10
        spacing: 14

        // tags 1-9: accent = viewed, bright = has windows, dim = empty
        // left click = view tag, right click = add/remove it from the view
        Row {
            Repeater {
                model: 9
                Rectangle {
                    id: tag
                    required property int index
                    readonly property int bit: 1 << index
                    readonly property bool viewed: (bar.mon.tags.selected & bit) !== 0
                    readonly property bool used: (bar.mon.tags.occupied & bit) !== 0
                    readonly property bool urgent: (bar.mon.tags.urgent & bit) !== 0
                    width: 26
                    height: bar.height
                    color: urgent ? C.C_URGENT : viewed ? C.C_ACCENT : "transparent"
                    BarText {
                        anchors.centerIn: parent
                        text: tag.index + 1
                        color: tag.viewed || tag.urgent ? C.C_BG : tag.used ? C.C_FG : C.C_MUTED
                    }
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        onClicked: mouse => Dwm.run(bar.mon, mouse.button === Qt.RightButton ? "toggleview" : "view", tag.bit)
                    }
                }
            }
        }

        BarText { text: bar.mon.layout; color: C.C_MUTED }

        BarText {
            text: bar.mon.title
            elide: Text.ElideRight
            Layout.fillWidth: true
        }

        // system tray: left click = activate, right click = menu, middle = secondary action
        Row {
            spacing: 6
            Repeater {
                model: SystemTray.items
                Item {
                    id: trayItem
                    required property var modelData
                    width: 18
                    height: bar.height
                    IconImage {
                        anchors.centerIn: parent
                        implicitSize: 16
                        source: trayItem.modelData.icon
                    }
                    QsMenuAnchor {
                        id: trayMenu
                        menu: trayItem.modelData.menu
                        anchor.window: bar
                        anchor.rect.x: trayItem.mapToItem(null, 0, 0).x
                        anchor.rect.y: bar.height
                    }
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                        onClicked: mouse => {
                            const it = trayItem.modelData;
                            if (mouse.button === Qt.MiddleButton) it.secondaryActivate();
                            else if (mouse.button === Qt.RightButton || it.onlyMenu) { if (it.hasMenu) trayMenu.open(); }
                            else it.activate();
                        }
                        onWheel: wheel => trayItem.modelData.scroll(wheel.angleDelta.y / 120, false)
                    }
                }
            }
        }

        // volume: scroll to change, click to mute
        IconText {
            readonly property var sink: Pipewire.defaultAudioSink
            readonly property int vol: sink ? Math.round(sink.audio.volume * 100) : 0
            readonly property bool muted: !sink || sink.audio.muted
            visible: !!sink
            icon: muted ? "\u{f0581}" : vol >= 60 ? "\u{f057e}" : vol >= 25 ? "\u{f0580}" : "\u{f057f}"
            text: muted ? "" : vol + "%"
            color: muted ? C.C_MUTED : C.C_FG
            MouseArea {
                anchors.fill: parent
                onClicked: Quickshell.execDetached(["wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "toggle"])
                onWheel: wheel => Quickshell.execDetached(["wpctl", "set-volume", "-l", "1.0",
                    "@DEFAULT_AUDIO_SINK@", wheel.angleDelta.y > 0 ? "5%+" : "5%-"])
            }
        }

        // network: active connection, refreshed every 10 s; click opens the control center
        IconText {
            id: net
            property string name: ""
            property bool wired: false
            icon: !name ? "\u{f05aa}" : wired ? "\u{f0200}" : "\u{f05a9}"
            text: name
            color: name ? C.C_FG : C.C_MUTED
            Process {
                id: netProc
                command: ["sh", "-c", "nmcli -t -f TYPE,NAME connection show --active | awk -F: '$1 !~ /loopback|bridge|tun/ {print; exit}'"]
                stdout: StdioCollector {
                    onStreamFinished: {
                        const line = this.text.trim();
                        const i = line.indexOf(":");
                        net.wired = line.startsWith("802-3-ethernet");
                        net.name = i < 0 ? "" : line.slice(i + 1);
                    }
                }
            }
            Timer { interval: 10000; running: true; repeat: true; triggeredOnStart: true; onTriggered: netProc.running = true }
            MouseArea { anchors.fill: parent; onClicked: Panels.toggleControl(bar.screen) }
        }

        // battery (UPower), red below 15% when not charging
        IconText {
            readonly property var dev: UPower.displayDevice
            readonly property int pct: Math.round(dev.percentage <= 1 ? dev.percentage * 100 : dev.percentage)
            readonly property bool charging: dev.state === UPowerDeviceState.Charging
            // battery_10 .. battery_90 are f007a .. f0082, full is f0079
            icon: charging ? "\u{f0084}" : pct <= 5 ? "\u{f0083}" : pct >= 95 ? "\u{f0079}"
                : String.fromCodePoint(0xf007a + Math.max(0, Math.min(8, Math.round(pct / 10) - 1)))
            text: pct + "%"
            color: pct <= 15 && !charging ? C.C_URGENT : C.C_FG
        }

        // notifications: click = history, right click = do not disturb
        IconText {
            readonly property int count: Notifs.history.values.length
            icon: Notifs.dnd ? "\u{f009b}" : count > 0 ? "\u{f009a}" : "\u{f009c}"
            text: !Notifs.dnd && count > 0 ? "" + count : ""
            color: Notifs.dnd ? C.C_URGENT : count > 0 ? C.C_FG : C.C_MUTED
            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onClicked: mouse => {
                    if (mouse.button === Qt.RightButton) Notifs.dnd = !Notifs.dnd;
                    else Notifs.historyOpen = !Notifs.historyOpen;
                }
            }
        }

        // clock
        SystemClock { id: clock; precision: SystemClock.Minutes }
        BarText { text: Qt.formatDateTime(clock.date, "ddd dd MMM  HH:mm") }

        // control center (also: quickshell ipc call cc toggle)
        IconText {
            icon: "\u{f035c}"
            color: Panels.controlOpen && Panels.screen === bar.screen ? C.C_ACCENT : C.C_FG
            MouseArea { anchors.fill: parent; anchors.margins: -4; onClicked: Panels.toggleControl(bar.screen) }
        }
    }

    // popups, top right under the bar
    PopupWindow {
        anchor.window: bar
        anchor.rect.x: bar.width - width - 8
        anchor.rect.y: bar.height + 8
        implicitWidth: 340
        implicitHeight: Math.max(1, popCol.implicitHeight)
        visible: Notifs.popups.length > 0 && !Notifs.historyOpen && !Panels.controlOpen
            && bar.screen === Quickshell.screens[0]
        color: C.C_BG
        Column {
            id: popCol
            spacing: 6
            Repeater {
                model: Notifs.popups
                NotificationCard { required property var modelData; notif: modelData }
            }
        }
    }

    // history panel, toggled from the bar or with Super+N
    PopupWindow {
        anchor.window: bar
        anchor.rect.x: bar.width - width - 8
        anchor.rect.y: bar.height + 8
        implicitWidth: 356
        implicitHeight: Math.min(histCol.implicitHeight + 16, 600)
        visible: Notifs.historyOpen && bar.screen === Quickshell.screens[0]
        color: C.C_BG
        Flickable {
            anchors.fill: parent
            anchors.margins: 8
            contentHeight: histCol.implicitHeight
            clip: true
            Column {
                id: histCol
                spacing: 6
                Row {
                    spacing: 16
                    BarText { text: Notifs.history.values.length + " notifications" }
                    BarText {
                        text: "clear all"
                        color: C.C_ACCENT
                        MouseArea { anchors.fill: parent; onClicked: Notifs.clearAll() }
                    }
                }
                Repeater {
                    model: Notifs.history
                    NotificationCard { required property var modelData; notif: modelData; timed: false }
                }
            }
        }
    }

    ControlCenter { bar: bar }
    PolkitDialog { bar: bar }
}
