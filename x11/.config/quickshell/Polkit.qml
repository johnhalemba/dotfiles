pragma Singleton
import Quickshell
import Quickshell.Services.Polkit

// the polkit authentication agent (replaces lxpolkit); PolkitDialog shows its requests
Singleton {
    property PolkitAgent agent: PolkitAgent {}
    readonly property var flow: agent.flow
    readonly property bool active: agent.isActive && flow !== null
}
