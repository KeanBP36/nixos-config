import QtQuick
import Quickshell
import Quickshell.Io

// Clipboard history, using cliphist + wl-clipboard
Column {
    id: root
    MatugenPalette { id: matugen }

    // Text colour (can be set by the parent)
    property color foreground: "white"

    signal backRequested()

    spacing: 10

    property var entries: []          // raw "id<TAB>preview" lines
    property string query: ""
    property string lastText: ""
    property string errorText: ""
    property string copiedId: ""
    property bool confirmClear: false

    readonly property var shown: {
        const q = query.toLowerCase()
        return entries.filter(line => preview(line).toLowerCase().indexOf(q) !== -1)
    }

    function entryId(line) {
        return line.substring(0, line.indexOf("\t"))
    }

    function preview(line) {
        const text = line.substring(line.indexOf("\t") + 1)
        const image = text.match(/^\[\[ binary data (.*) \]\]$/)
        return image ? "󰋩  Image / file · " + image[1] : text
    }

    function refresh() {
        if (!listProc.running && !actionProc.running)
            listProc.running = true
    }

    function copyEntry(line) {
        // The line is passed as an argument, so it is never run as shell code
        Quickshell.execDetached([
            "sh", "-c", "printf '%s\\n' \"$1\" | cliphist decode | wl-copy",
            "sh", line
        ])
        root.copiedId = entryId(line)
        copiedTimer.restart()
    }

    function removeEntry(line) {
        if (actionProc.running)
            return

        actionProc.command = [
            "sh", "-c", "printf '%s\\n' \"$1\" | cliphist delete",
            "sh", line
        ]
        actionProc.running = true
    }

    // Clears the saved history (first click asks to confirm)
    function clearAll() {
        if (!root.confirmClear) {
            root.confirmClear = true
            confirmTimer.restart()
            return
        }

        if (actionProc.running)
            return

        root.confirmClear = false
        actionProc.command = ["cliphist", "wipe"]
        actionProc.running = true
    }

    function setEntries(text) {
        if (text === root.lastText)
            return

        root.lastText = text
        const oldY = list.contentY
        root.entries = text.split("\n").filter(line => line.indexOf("\t") !== -1)

        Qt.callLater(() => {
            list.contentY = Math.max(0, Math.min(oldY, list.contentHeight - list.height))
        })
    }

    onVisibleChanged: {
        confirmClear = false
        if (!visible)
            search.text = ""
    }

    Process {
        id: listProc
        command: ["cliphist", "-preview-width", "500", "list"]

        stdout: StdioCollector {
            id: listOutput
        }

        onExited: exitCode => {
            if (exitCode === 0) {
                root.errorText = ""
                Qt.callLater(() => root.setEntries(listOutput.text))
            } else {
                root.errorText = "Couldn't read history. Check cliphist is set up."
            }
        }
    }

    Process {
        id: actionProc

        onExited: exitCode => {
            if (exitCode !== 0)
                console.warn("cliphist action failed:", exitCode)
            Qt.callLater(root.refresh)
        }
    }

    // Refresh while the page is open
    Timer {
        interval: 1500
        repeat: true
        running: root.visible
        triggeredOnStart: true
        onTriggered: root.refresh()
    }

    Timer {
        id: copiedTimer
        interval: 1200
        onTriggered: root.copiedId = ""
    }

    Timer {
        id: confirmTimer
        interval: 3000
        onTriggered: root.confirmClear = false
    }

    // =================================
    // Header
    // =================================

    Row {
        width: parent.width
        height: 34
        spacing: 10

        PillButton {
            width: 34
            height: 34
            label: "󰁍"
            textSize: 18
            onClicked: root.backRequested()
        }

        Text {
            text: "Clipboard"
            color: root.foreground
            font.pixelSize: 18
            font.bold: true
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    // =================================
    // Search
    // =================================

    Rectangle {
        width: parent.width
        height: 38
        radius: height / 2
        color: Qt.alpha(matugen.primary, 0.18)

        TextInput {
            id: search
            anchors.fill: parent
            anchors.leftMargin: 16
            anchors.rightMargin: 16
            verticalAlignment: TextInput.AlignVCenter
            color: root.foreground
            selectionColor: Qt.alpha(matugen.primary, 0.6)
            font.pixelSize: 12
            clip: true
            onTextChanged: {
                root.query = text
                list.contentY = 0
            }
        }

        Text {
            anchors.left: search.left
            anchors.verticalCenter: parent.verticalCenter
            visible: search.text === ""
            text: "Search history..."
            color: Qt.alpha(root.foreground, 0.5)
            font.pixelSize: 12
        }
    }

    // =================================
    // Count + Clear all
    // =================================

    Item {
        width: parent.width
        height: 28

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 4
            anchors.verticalCenter: parent.verticalCenter
            text: root.entries.length + (root.entries.length === 1 ? " item" : " items")
            color: Qt.alpha(root.foreground, 0.7)
            font.pixelSize: 12
        }

        PillButton {
            anchors.right: parent.right
            width: 96
            height: 28
            visible: root.entries.length > 0
            label: root.confirmClear ? "Confirm?" : "Clear all"
            danger: root.confirmClear
            onClicked: root.clearAll()
        }
    }

    Text {
        width: parent.width
        visible: text !== ""
        text: root.errorText !== ""
            ? root.errorText
            : root.shown.length === 0
                ? (root.query !== "" ? "No matches" : "Clipboard history is empty")
                : ""
        color: Qt.alpha(root.foreground, 0.7)
        font.pixelSize: 12
        wrapMode: Text.Wrap
        leftPadding: 4
    }

    // =================================
    // History list
    // =================================

    ListView {
        id: list

        width: root.width
        height: Math.max(0, root.height - y)
        clip: true
        spacing: 8
        boundsBehavior: Flickable.StopAtBounds

        model: root.shown

        delegate: Rectangle {
            id: card

            required property string modelData
            readonly property bool copied: root.copiedId === root.entryId(modelData)

            width: list.width
            height: Math.max(48, entryText.implicitHeight + 24)
            radius: 14

            color: copied
                ? Qt.alpha(matugen.primary, 0.55)
                : cardMouse.containsMouse
                    ? Qt.alpha(matugen.primary, 0.38)
                    : Qt.alpha(matugen.primary, 0.24)

            Behavior on color {
                ColorAnimation { duration: 120 }
            }

            // Click the card to copy it again
            MouseArea {
                id: cardMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.copyEntry(card.modelData)
            }

            Text {
                id: entryText
                anchors.left: parent.left
                anchors.right: removeButton.left
                anchors.leftMargin: 14
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter

                text: card.copied ? "󰄬  Copied" : root.preview(card.modelData)
                textFormat: Text.PlainText
                color: root.foreground
                font.pixelSize: 12
                wrapMode: Text.Wrap
                maximumLineCount: 3
                elide: Text.ElideRight
            }

            PillButton {
                id: removeButton
                anchors.right: parent.right
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                width: 30
                height: 30
                label: "󰅖"
                textSize: 15
                onClicked: root.removeEntry(card.modelData)
            }
        }
    }

    // Reusable pill button
    component PillButton: Rectangle {
        id: pill

        property string label
        property int textSize: 11
        property bool danger: false

        signal clicked()

        radius: height / 2

        color: danger
            ? Qt.alpha(matugen.error, 0.55)
            : pillMouse.pressed
                ? Qt.alpha(matugen.primary, 0.75)
                : pillMouse.containsMouse
                    ? Qt.alpha(matugen.primary, 0.55)
                    : Qt.alpha(matugen.primary, 0.28)

        Behavior on color {
            ColorAnimation { duration: 120 }
        }

        Text {
            anchors.centerIn: parent
            text: pill.label
            color: root.foreground
            font.pixelSize: pill.textSize
        }

        MouseArea {
            id: pillMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: pill.clicked()
        }
    }
}
