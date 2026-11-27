import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Bluetooth
import Quickshell.Networking
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import "colors.js" as C

// macOS-style control center, drops down at the top right of the bar
PopupWindow {
    id: cc
    required property var bar
    anchor.window: bar
    anchor.rect.x: bar.width - width - 8
    anchor.rect.y: bar.height + 8
    implicitWidth: 360
    implicitHeight: body.implicitHeight + 24
    visible: Panels.controlOpen && Panels.screen === bar.screen
    color: "transparent"
    // grabFocus is Wayland-only; on X11 take input focus explicitly (needed for Esc)
    // and close as soon as it is lost (click elsewhere, or dwm focusing another window)
    property bool hadFocus: false
    Timer {
        id: focusRetry   // the window has to be mapped before it can take focus
        interval: 50
        repeat: true
        property int tries: 0
        onRunningChanged: if (running) tries = 0
        onTriggered: {
            if (!cc.visible || panel.Window.active || ++tries > 20) { stop(); panel.forceActiveFocus(); return; }
            Panels.takeFocus(panel);
        }
    }

    property string expanded: ""      // which list is open: "", "wifi", "bt", "sound"
    function expand(name) { cc.expanded = cc.expanded === name ? "" : name; }
    function run(cmd) { Quickshell.execDetached(cmd); }
    function inTerminal(cmd) { Panels.controlOpen = false; Quickshell.execDetached(["st", "-e", ...cmd]); }
    function pct(v) { return Math.round(v <= 1 ? v * 100 : v); }

    // password prompt for joining a new secured Wi-Fi network (shown above the list)
    property string pwSsid: ""
    property string pwError: ""
    property bool pwBusy: false
    function askPassword(ssid) {
        cc.pwSsid = ssid;
        cc.pwError = "";
        pwField.clear();
        Qt.callLater(() => pwField.focusInput());
    }
    function cancelPassword() {
        cc.pwSsid = "";
        cc.pwError = "";
        pwField.clear();
        panel.forceActiveFocus();
    }
    function joinWifi(pw) {
        cc.pwBusy = true;
        cc.pwError = "";
        wifiJoin.command = ["nmcli", "device", "wifi", "connect", cc.pwSsid, "password", pw];
        wifiJoin.running = true;
    }
    Process {
        id: wifiJoin
        stderr: StdioCollector { id: joinErr }
        onExited: code => {
            cc.pwBusy = false;
            if (code === 0) { cc.cancelPassword(); return; }
            const msg = joinErr.text.trim().replace(/^Error: /, "");
            cc.pwError = /secrets|password|802-11-wireless-security/i.test(msg) ? "Wrong password" : msg || "Could not connect";
            pwField.clear();
            pwField.focusInput();
        }
    }

    readonly property var wifi: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property var wifiNet: wifi ? wifi.networks.values.find(n => n.connected) ?? null : null
    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool btOn: adapter !== null && adapter.enabled
    readonly property var btConnected: adapter ? adapter.devices.values.filter(d => d.connected) : []
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var source: Pipewire.defaultAudioSource

    PwObjectTracker { objects: [cc.sink, cc.source] }

    // scan for networks / devices only while their list is open
    function updateScans() {
        if (cc.wifi) cc.wifi.scannerEnabled = cc.visible && cc.expanded === "wifi";
        const disc = cc.visible && cc.expanded === "bt" && cc.btOn;
        if (cc.adapter && cc.adapter.discovering !== disc) cc.adapter.discovering = disc;
    }
    onExpandedChanged: updateScans()
    onVisibleChanged: {
        if (visible) {
            brightGet.running = true;
            cc.hadFocus = false;
            panel.hadHover = false;
            focusRetry.restart();
        } else {
            cc.expanded = "";
            if (!cc.pwBusy) cc.cancelPassword();
        }
        updateScans();
    }

    // brightness via brightnessctl ("device,class,current,percent,max")
    property real brightness: 1
    property int brightPending: -1
    Process {
        id: brightGet
        command: ["brightnessctl", "-m"]
        stdout: StdioCollector {
            onStreamFinished: {
                const f = this.text.trim().split(",");
                if (f.length >= 5) cc.brightness = parseInt(f[2]) / parseInt(f[4]);
            }
        }
    }
    // drags fire fast; send at most one brightnessctl every 40 ms
    Timer {
        id: brightSet
        interval: 40
        onTriggered: {
            if (cc.brightPending >= 0) cc.run(["brightnessctl", "-q", "set", cc.brightPending + "%"]);
            cc.brightPending = -1;
        }
    }

    // two clicks to confirm restart / shut down
    component PowerButton: Rectangle {
        id: pb
        property string label
        property var command
        property bool confirm: false
        property bool armed: false
        Layout.fillWidth: true
        implicitHeight: 30
        radius: 10
        color: armed ? C.C_URGENT : pbMouse.containsMouse ? C.C_BG : C.C_BG_ALT
        BarText { anchors.centerIn: parent; text: pb.armed ? "sure?" : pb.label; color: pb.armed ? C.C_BG : C.C_FG }
        MouseArea {
            id: pbMouse
            anchors.fill: parent
            hoverEnabled: true
            onClicked: {
                if (pb.confirm && !pb.armed) { pb.armed = true; disarm.restart(); return; }
                pb.armed = false;
                Panels.controlOpen = false;
                cc.run(pb.command);
            }
        }
        Timer { id: disarm; interval: 3000; onTriggered: pb.armed = false }
    }

    component Section: Rectangle {
        default property alias content: inner.data
        Layout.fillWidth: true
        implicitHeight: inner.implicitHeight + 16
        radius: 12
        color: C.C_BG_ALT
        ColumnLayout {
            id: inner
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: 8 }
            spacing: 2
        }
    }

    component Header: BarText {
        color: C.C_MUTED
        font.pixelSize: 11
        font.bold: true
        Layout.leftMargin: 8
        Layout.topMargin: 4
    }

    Rectangle {
        id: panel
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: Panels.controlOpen = false
        readonly property bool windowActive: Window.active
        onWindowActiveChanged: {
            if (windowActive) cc.hadFocus = true;
            else if (cc.hadFocus && cc.visible) Panels.controlOpen = false;
        }
        // close when the mouse leaves, once it has been inside (it opens with the mouse on the bar)
        property bool hadHover: false
        HoverHandler {
            id: hover
            onHoveredChanged: {
                if (hovered) { panel.hadHover = true; leaveClose.stop(); }
                else if (panel.hadHover && cc.pwSsid === "") leaveClose.restart();   // not while typing a password
            }
        }
        Timer {
            id: leaveClose
            interval: 250   // forgive brief slips past the edge
            onTriggered: if (!hover.hovered && cc.visible) Panels.controlOpen = false
        }
        radius: 16
        color: C.C_BG
        border.width: 1
        border.color: C.C_BG_ALT

        ColumnLayout {
            id: body
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: 12 }
            spacing: 10

            // ---- toggles ----
            GridLayout {
                columns: 2
                columnSpacing: 10
                rowSpacing: 10
                Layout.fillWidth: true

                Tile {
                    Layout.fillWidth: true
                    Layout.preferredWidth: 1
                    title: "Wi-Fi"
                    subtitle: !Networking.wifiHardwareEnabled ? "Hardware switch off"
                        : !Networking.wifiEnabled ? "Off"
                        : cc.wifiNet ? cc.wifiNet.name : "Not connected"
                    active: Networking.wifiEnabled
                    expandable: true
                    expanded: cc.expanded === "wifi"
                    onToggled: Networking.wifiEnabled = !Networking.wifiEnabled
                    onExpandClicked: cc.expand("wifi")
                }
                Tile {
                    Layout.fillWidth: true
                    Layout.preferredWidth: 1
                    title: "Bluetooth"
                    subtitle: !cc.adapter ? "No adapter" : !cc.btOn ? "Off"
                        : cc.btConnected.length > 0 ? cc.btConnected[0].name : "On"
                    active: cc.btOn
                    expandable: cc.adapter !== null
                    expanded: cc.expanded === "bt"
                    onToggled: if (cc.adapter) cc.adapter.enabled = !cc.adapter.enabled
                    onExpandClicked: cc.expand("bt")
                }
                Tile {
                    Layout.fillWidth: true
                    Layout.preferredWidth: 1
                    title: "Do Not Disturb"
                    subtitle: Notifs.dnd ? "On" : Notifs.history.values.length + " notifications"
                    active: Notifs.dnd
                    expandable: true
                    onToggled: Notifs.dnd = !Notifs.dnd
                    onExpandClicked: Notifs.historyOpen = true   // closes this panel
                }
                Tile {
                    Layout.fillWidth: true
                    Layout.preferredWidth: 1
                    title: "Sound"
                    subtitle: !cc.sink ? "No output" : cc.sink.description || cc.sink.name
                    active: cc.sink !== null && !cc.sink.audio.muted
                    expandable: true
                    expanded: cc.expanded === "sound"
                    onToggled: if (cc.sink) cc.sink.audio.muted = !cc.sink.audio.muted
                    onExpandClicked: cc.expand("sound")
                }
            }

            // ---- Wi-Fi networks ----
            Section {
                visible: cc.expanded === "wifi"
                Header {
                    visible: cc.pwSsid !== ""
                    text: "PASSWORD FOR " + cc.pwSsid.toUpperCase()
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }
                PasswordField {
                    id: pwField
                    visible: cc.pwSsid !== ""
                    Layout.fillWidth: true
                    Layout.margins: 4
                    busy: cc.pwBusy
                    onAccepted: v => cc.joinWifi(v)
                    onCancelled: cc.cancelPassword()
                }
                BarText {
                    visible: cc.pwSsid !== "" && cc.pwError !== ""
                    text: cc.pwError
                    color: C.C_URGENT
                    font.pixelSize: 11
                    wrapMode: Text.Wrap
                    Layout.fillWidth: true
                    Layout.leftMargin: 8
                }
                Header { text: !Networking.wifiEnabled ? "WI-FI IS OFF" : "NETWORKS" }
                Repeater {
                    model: !cc.wifi || !Networking.wifiEnabled ? []
                        : cc.wifi.networks.values.slice()
                            .sort((a, b) => (b.connected - a.connected) || (b.signalStrength - a.signalStrength))
                            .slice(0, 12)
                    ListRow {
                        required property var modelData
                        readonly property bool secured: modelData.security !== WifiSecurityType.Open
                            && modelData.security !== WifiSecurityType.Owe
                        readonly property int strength: cc.pct(modelData.signalStrength)
                        text: modelData.name
                        current: modelData.connected
                        detail: (modelData.stateChanging ? "…  " : "")
                            + (strength > 75 ? "▂▄▆█" : strength > 50 ? "▂▄▆ " : strength > 25 ? "▂▄  " : "▂   ")
                        readonly property bool enterprise: modelData.security === WifiSecurityType.Wpa2Eap
                            || modelData.security === WifiSecurityType.WpaEap
                            || modelData.security === WifiSecurityType.Wpa3SuiteB192
                        // click: connect / disconnect; unknown secured networks ask for the password
                        // (802.1X networks need more than a password: set those up in nmtui)
                        onClicked: {
                            if (modelData.connected) modelData.disconnect();
                            else if (modelData.known || !secured) modelData.connect();
                            else if (enterprise) cc.inTerminal(["nmtui", "connect", modelData.name]);
                            else cc.askPassword(modelData.name);
                        }
                        // right click: forget a saved network
                        onRightClicked: if (modelData.known) modelData.forget()
                    }
                }
                ListRow { text: "Network settings…"; onClicked: cc.inTerminal(["nmtui"]) }
            }

            // ---- Bluetooth devices ----
            Section {
                visible: cc.expanded === "bt"
                Header {
                    text: !cc.btOn ? "BLUETOOTH IS OFF"
                        : cc.adapter.discovering ? "DEVICES  ·  searching…" : "DEVICES"
                }
                Repeater {
                    model: !cc.btOn ? []
                        : cc.adapter.devices.values
                            // hide nameless devices (BlueZ falls back to the address)
                            .filter(d => d.name && d.name !== d.address.replace(/:/g, "-"))
                            .sort((a, b) => (b.connected - a.connected) || (b.paired - a.paired))
                            .slice(0, 12)
                    ListRow {
                        id: btRow
                        required property var modelData
                        text: modelData.name
                        current: modelData.connected
                        detail: modelData.state === BluetoothDeviceState.Connecting ? "connecting…"
                            : modelData.state === BluetoothDeviceState.Disconnecting ? "disconnecting…"
                            : modelData.pairing ? "pairing…"
                            : modelData.connected ? (modelData.batteryAvailable ? cc.pct(modelData.battery) + "%" : "connected")
                            : modelData.paired ? "" : "pair"
                        onClicked: {
                            if (modelData.connected) modelData.disconnect();
                            else if (modelData.paired) modelData.connect();
                            else { modelData.trusted = true; modelData.pair(); }
                        }
                        // right click: forget a paired device
                        onRightClicked: if (modelData.paired) modelData.forget()
                        Connections {
                            target: btRow.modelData
                            function onPairedChanged() { if (btRow.modelData.paired) btRow.modelData.connect(); }
                        }
                    }
                }
                ListRow { text: "Bluetooth settings…"; onClicked: cc.inTerminal(["bluetoothctl"]) }
            }

            // ---- audio devices ----
            Section {
                visible: cc.expanded === "sound"
                Header { text: "OUTPUT" }
                Repeater {
                    model: Pipewire.nodes.values.filter(n => n.isSink && !n.isStream && n.audio)
                    ListRow {
                        required property var modelData
                        text: modelData.description || modelData.nickname || modelData.name
                        current: modelData === cc.sink
                        onClicked: Pipewire.preferredDefaultAudioSink = modelData
                    }
                }
                Header { text: "INPUT" }
                Repeater {
                    model: Pipewire.nodes.values.filter(n => !n.isSink && !n.isStream && n.audio)
                    ListRow {
                        required property var modelData
                        text: modelData.description || modelData.nickname || modelData.name
                        current: modelData === cc.source
                        onClicked: Pipewire.preferredDefaultAudioSource = modelData
                    }
                }
                ListRow { text: "Mixer…"; onClicked: cc.inTerminal(["wpctl", "status"]) }
            }

            // ---- sliders ----
            Section {
                SliderRow {
                    Layout.fillWidth: true
                    label: "Display"
                    value: cc.brightness
                    onMoved: v => {
                        cc.brightness = v;
                        cc.brightPending = Math.max(1, Math.round(v * 100));   // never fully black
                        if (!brightSet.running) brightSet.start();
                    }
                }
                SliderRow {
                    Layout.fillWidth: true
                    label: "Sound"
                    value: cc.sink ? cc.sink.audio.volume : 0
                    muted: cc.sink ? cc.sink.audio.muted : true
                    onMoved: v => { if (cc.sink) { cc.sink.audio.volume = v; cc.sink.audio.muted = false; } }
                    onLabelClicked: if (cc.sink) cc.sink.audio.muted = !cc.sink.audio.muted
                }
                SliderRow {
                    Layout.fillWidth: true
                    label: "Mic"
                    value: cc.source ? cc.source.audio.volume : 0
                    muted: cc.source ? cc.source.audio.muted : true
                    onMoved: v => { if (cc.source) { cc.source.audio.volume = v; cc.source.audio.muted = false; } }
                    onLabelClicked: if (cc.source) cc.source.audio.muted = !cc.source.audio.muted
                }
            }

            // ---- battery and power ----
            RowLayout {
                Layout.fillWidth: true
                Layout.leftMargin: 4
                readonly property var dev: UPower.displayDevice
                BarText {
                    text: "Battery " + cc.pct(parent.dev.percentage) + "%"
                        + (parent.dev.state === UPowerDeviceState.Charging ? "  ·  charging"
                            : parent.dev.state === UPowerDeviceState.FullyCharged ? "  ·  full" : "")
                    color: C.C_MUTED
                }
            }
            RowLayout {
                Layout.fillWidth: true
                spacing: 8
                PowerButton { label: "Lock"; command: ["loginctl", "lock-session"] }
                PowerButton { label: "Sleep"; command: ["systemctl", "suspend"] }
                PowerButton { label: "Restart"; command: ["systemctl", "reboot"]; confirm: true }
                PowerButton { label: "Off"; command: ["systemctl", "poweroff"]; confirm: true }
            }
        }
    }
}
