import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

// Workspace dots for Hyprland and MangoWC (colors and screen come from the bar)
Item {
    id: root

    required property var screen

    property color foreground: "white"
    property color highlight: "#bb86fc"
    property color urgent: "#f28c9a"

    implicitWidth: compositor === "hyprland"
        ? hyprWorkspaces.implicitWidth
        : workspaces.implicitWidth
    implicitHeight: 12

    // =========================
    // COMPOSITOR DETECTION
    // =========================

    property string compositor: ""

    function activateCompositor(name) {
        root.compositor = name

        if (name === "hyprland") {
            mangoWatcher.running = false
        } else {
            seedMangoPlaceholders()
            mangoInit.running = true
            mangoWatcher.running = true
        }
    }

    Process {
        id: hyprlandDetect

        command: ["sh", "-c", "printf '%s' \"$HYPRLAND_INSTANCE_SIGNATURE\""]
        running: true

        stdout: StdioCollector {
            onStreamFinished: {
                root.activateCompositor(
                    this.text.trim().length > 0 ? "hyprland" : "mango"
                )
            }
        }
    }

    // =========================
    // WORKSPACES (MODEL)
    // =========================

    ListModel {
        id: workspaceModel
    }

    function switchWorkspace(id) {
        if (root.compositor === "hyprland") {
            Hyprland.dispatch("workspace " + id)
        } else if (root.compositor === "mango") {
            Quickshell.execDetached(["mmsg", "dispatch", "view," + id])
        }
    }

    // ---- Hyprland ----

    ScriptModel {
        id: hyprWorkspaceModel

        values: {
            if (root.compositor !== "hyprland")
                return []

            var mon = Hyprland.monitorFor(root.screen)
            var all = Hyprland.workspaces.values
            var result = []

            for (var i = 0; i < all.length; ++i) {
                var ws = all[i]

                if (ws.id <= 0)
                    continue

                var sameMonitor = ws.monitor
                    && (ws.monitor === mon
                        || ws.monitor.name === root.screen.name)

                if (sameMonitor)
                    result.push(ws)
            }

            result.sort((a, b) => a.id - b.id)
            return result
        }
    }

    // ---- MangoWC ----

    function seedMangoPlaceholders() {
        workspaceModel.clear()

        for (var i = 1; i <= 9; ++i) {
            workspaceModel.append({
                workspaceId: i,
                focused: false,
                occupied: false,
                urgent: false
            })
        }
    }

    function handleMangoUpdate(text) {
        var parsed

        try {
            parsed = JSON.parse(text)
        } catch (e) {
            console.log("MangoWC workspace parse failed:", e)
            return
        }

        var monitors = parsed.all_tags

        if (!Array.isArray(monitors))
            return

        var mine = null

        for (var i = 0; i < monitors.length; ++i) {
            if (monitors[i].monitor === root.screen.name) {
                mine = monitors[i]
                break
            }
        }

        if (!mine || !Array.isArray(mine.tags))
            return

        workspaceModel.clear()

        for (var j = 0; j < mine.tags.length; ++j) {
            var tag = mine.tags[j]

            workspaceModel.append({
                workspaceId: tag.index,
                focused: !!tag.is_active,
                occupied: tag.client_count > 0,
                urgent: !!tag.is_urgent
            })
        }
    }

    Process {
        id: mangoInit

        command: ["mmsg", "get", "all-tags"]
        running: false

        stdout: StdioCollector {
            onStreamFinished: {
                root.handleMangoUpdate(this.text)

                if (root.compositor === "mango")
                    mangoWatcher.running = true
            }
        }
    }

    Process {
        id: mangoWatcher

        command: ["mmsg", "watch", "all-tags"]
        running: false

        stdout: SplitParser {
            splitMarker: "\n"

            onRead: data => {
                var line = data.trim()

                if (line.length > 0)
                    root.handleMangoUpdate(line)
            }
        }

        onExited: (exitCode, exitStatus) => {
            if (root.compositor === "mango")
                mangoRestartTimer.start()
        }
    }

    Timer {
        id: mangoRestartTimer

        interval: 2000
        repeat: false

        onTriggered: {
            if (root.compositor === "mango" && !mangoWatcher.running)
                mangoWatcher.running = true
        }
    }

    // =========================
    // WORKSPACE DOTS (MANGO)
    // =========================

    Row {
        id: workspaces

        anchors.verticalCenter: parent.verticalCenter

        spacing: 9
        visible: root.compositor !== "hyprland"

        Repeater {
            model: workspaceModel

            Rectangle {
                id: dot

                required property var workspaceId
                required property bool focused
                required property bool occupied
                required property bool urgent

                property bool hovered: false

                width: 12
                height: 12
                radius: width / 2

                color: dot.urgent
                    ? root.urgent
                    : dot.focused
                        ? root.highlight
                        : dot.occupied
                            ? Qt.alpha(root.highlight, 0.45)
                            : "transparent"

                border.width: dot.focused || dot.occupied || dot.urgent ? 0 : 1.5
                border.color: dot.hovered
                    ? root.foreground
                    : Qt.darker(root.foreground, 1.2)

                scale: dot.hovered ? 1.15 : 1.0

                Behavior on color { ColorAnimation { duration: 120 } }
                Behavior on border.color { ColorAnimation { duration: 120 } }
                Behavior on scale { NumberAnimation { duration: 100 } }

                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -6
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor

                    onEntered: dot.hovered = true
                    onExited: dot.hovered = false
                    onClicked: root.switchWorkspace(dot.workspaceId)
                }
            }
        }
    }

    // =========================
    // WORKSPACE DOTS (HYPRLAND)
    // =========================

    Row {
        id: hyprWorkspaces

        anchors.verticalCenter: parent.verticalCenter

        spacing: 9
        visible: root.compositor === "hyprland"

        Repeater {
            model: hyprWorkspaceModel

            Rectangle {
                id: hdot

                required property var modelData

                property bool hovered: false

                readonly property bool active:
                    modelData.monitor
                    && modelData.monitor.activeWorkspace === modelData

                width: 12
                height: 12
                radius: width / 2

                color: modelData.urgent
                    ? root.urgent
                    : hdot.active
                        ? root.highlight
                        : Qt.alpha(root.highlight, 0.45)

                border.width: 0
                scale: hdot.hovered ? 1.15 : 1.0

                Behavior on color { ColorAnimation { duration: 120 } }
                Behavior on scale { NumberAnimation { duration: 100 } }

                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -6
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor

                    onEntered: hdot.hovered = true
                    onExited: hdot.hovered = false
                    onClicked: hdot.modelData.activate()
                }
            }
        }
    }
}
