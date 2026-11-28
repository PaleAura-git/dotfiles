pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import "Logic.js" as Logic

QtObject {
    id: desktop
    property var windows: []
    property var showing: ({})
    readonly property var occupied: Array.from(new Set(windows.map(w => w.workspace)))
    property var recent: ({})
    // Fixed desk names (~/.config/quickshell/folio/desk-names.json), e.g. {"3": "Obsidian"}
    property var names: ({})
    property FileView namesFile: FileView {
        path: Theme.configHome + "/quickshell/folio/desk-names.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            try {
                desktop.names = JSON.parse(text());
            } catch (_) {
                desktop.names = {};
            }
            Logic.setDeskNames(desktop.names);
        }
    }
    property FileView history: FileView {
        path: Theme.stateHome + "/ws/state.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            try {
                desktop.recent = JSON.parse(text()).recent || {};
            } catch (_) {
                desktop.recent = {};
            }
        }
    }
    property var waitingSince: ({})
    function noteWaiting(desks): void {
        const next = {};
        let changed = Object.keys(waitingSince).length !== desks.length;
        for (const desk of desks) {
            next[desk] = waitingSince[desk] || new Date();
            changed = changed || !waitingSince[desk];
        }
        if (changed)
            waitingSince = next;
    }
    property var spans: []
    property var lastSeen: ({})
    property string today: Logic.dayKey(Date.now())
    property string notedDesk: ""
    property bool notedBusy: false
    function note(): void {
        const now = Date.now();
        const key = Logic.dayKey(now);
        let next = spans;
        if (key !== today) {
            next = [];
            today = key;
        }
        const output = Object.keys(showing)[0];
        const desk = output ? showing[output] : "";
        notedDesk = desk;
        notedBusy = windows.some(w => w.workspace === desk);
        if (desk && !ShellState.locked && notedBusy) {
            next = Logic.noteSpan(next, now, desk, Logic.deskName(windows, desk, desktop.names));
            const seen = Object.assign({}, lastSeen);
            seen[desk] = now;
            lastSeen = seen;
        }
        spans = next;
    }
    property FileView dayFile: FileView {
        path: Quickshell.statePath("day-" + desktop.today + ".json")
        printErrors: false
        atomicWrites: true
        onLoaded: {
            if (desktop.spans.length > 0)
                return;
            try {
                const value = JSON.parse(text());
                if (Array.isArray(value)) {
                    desktop.spans = value;
                    const seen = {};
                    for (const span of value)
                        seen[span.desk] = Math.max(seen[span.desk] || 0, span.to);
                    desktop.lastSeen = Object.assign(seen, desktop.lastSeen);
                }
            } catch (_) {}
        }
    }
    property Timer minute: Timer {
        interval: 60000
        running: true
        repeat: true
        onTriggered: {
            desktop.note();
            if (desktop.spans.length > 0)
                desktop.dayFile.setText(JSON.stringify(desktop.spans));
        }
    }
    property bool pending: false
    function iconFor(app: string): string {
        const entry = DesktopEntries.heuristicLookup(app);
        const name = entry?.icon || app;
        if (!name)
            return "";
        if (name.startsWith("/"))
            return "file://" + name;
        return Quickshell.hasThemeIcon(name) ? Quickshell.iconPath(name) : "";
    }
    function refresh(): void {
        pending = true;
        debounce.restart();
    }
    property Timer debounce: Timer {
        interval: 40
        onTriggered: {
            if (!query.running) {
                desktop.pending = false;
                query.running = true;
            }
        }
    }
    property Process query: Process {
        // Hyprland port: one JSON blob with clients + monitors instead of `swaymsg -t get_tree`
        command: ["sh", "-c", "printf '{\"clients\":'; hyprctl -j clients; printf ',\"monitors\":'; hyprctl -j monitors; printf '}'"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const state = JSON.parse(text);
                    desktop.windows = Logic.hyprWindows(state);
                    desktop.showing = Logic.hyprShowing(state);
                    const shown = desktop.showing[Object.keys(desktop.showing)[0]] ?? "";
                    if (shown !== desktop.notedDesk || desktop.windows.some(w => w.workspace === shown) !== desktop.notedBusy)
                        desktop.note();
                } catch (error) {
                    console.warn("Folio window list:", error);
                }
            }
        }
        onExited: {
            if (desktop.pending)
                desktop.debounce.restart();
        }
    }
    // Hyprland port: refresh on any compositor event instead of `swaymsg -t subscribe`
    property Connections events: Connections {
        target: Hyprland
        function onRawEvent(event) {
            desktop.refresh();
        }
    }
    Component.onCompleted: refresh()
}
