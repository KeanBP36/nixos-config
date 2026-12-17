import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris

// Music player + cava visualizer, self-contained (colors are passed in by the bar)
Item {
    id: root

    // ---- Theme ----
    property color foreground: "white"
    property color accent: "#bb86fc"
    property color accentText: "black"

    // ---- Audio levels (cava) ----
    property var levels: [0, 0, 0, 0, 0, 0, 0, 0]

    // ---- Player selection ----
    // Prefer whatever is playing; when paused, stay on the last one that played
    readonly property var playingPlayer: Mpris.players.values.find(p => p.isPlaying) ?? null
    property var lastPlayer: null
    onPlayingPlayerChanged: if (playingPlayer)
        lastPlayer = playingPlayer

    readonly property var player: {
        const all = Mpris.players.values;
        if (playingPlayer)
            return playingPlayer;
        if (lastPlayer && all.indexOf(lastPlayer) !== -1)
            return lastPlayer;
        return all.length > 0 ? all[0] : null;
    }

    readonly property bool hasPlayer: player !== null
    readonly property bool isPlaying: player?.isPlaying ?? false
    readonly property real progressPercent: player && player.positionSupported && player.lengthSupported && player.length > 0 ? Math.max(0, Math.min(1, player.position / player.length)) : 0

    implicitWidth: contentRow.implicitWidth + 20
    implicitHeight: 32

    // Shared capsule behind everything
    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: Qt.alpha(root.foreground, 0.00)
    }

    Process {
        id: cava

        command: ["bash", "-c", "printf '%s\\n' " + "'[general]' 'framerate = 30' 'bars = 8' 'autosens = 1' 'sensitivity = 100' " + "'[input]' 'method = pulse' 'source = auto' " + "'[output]' 'method = raw' 'channels = mono' 'data_format = ascii' " + "'ascii_max_range = 100' 'bar_delimiter = 59' 'frame_delimiter = 10' " + "'[smoothing]' 'monstercat = 1' 'waves = 0' 'gravity = 100' " + "'integral = 70' 'ignore = 0' " + "| cava -p /dev/stdin"]

        running: true

        stdout: SplitParser {
            splitMarker: "\n"

            onRead: data => {
                const values = data.trim().split(";");

                if (values.length < 8)
                    return;
                root.levels = values.slice(0, 8).map(v => Math.max(0, Math.min(1, (parseFloat(v) || 0) / 100)));
            }
        }

        stderr: SplitParser {
            splitMarker: "\n"
            onRead: data => console.log("CAVA:", data)
        }
    }

    // MPRIS position doesn't update by itself, so refresh it while playing
    Timer {
        interval: 1000
        running: root.isPlaying
        repeat: true
        onTriggered: root.player.positionChanged()
    }

    // ---- Button used for previous / next ----
    component SkipButton: Rectangle {
        id: btn

        property string icon
        signal clicked

        Layout.preferredWidth: 20
        Layout.preferredHeight: 20
        radius: 10
        color: area.containsMouse ? Qt.alpha(root.foreground, 0.15) : "transparent"
        opacity: enabled ? 1.0 : 0.35
        scale: area.pressed ? 0.9 : 1.0

        Behavior on color {
            ColorAnimation {
                duration: 100
            }
        }
        Behavior on scale {
            NumberAnimation {
                duration: 80
            }
        }

        Text {
            anchors.centerIn: parent
            text: btn.icon
            font.pixelSize: 13
            color: area.containsMouse ? root.accent : root.foreground
        }

        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: btn.clicked()
        }
    }

    // ---- Player ----
    RowLayout {
        id: contentRow
        anchors.centerIn: parent
        spacing: 6

        // Visualizer (stays visible even without a media player)
        Row {
            Layout.preferredWidth: 38
            Layout.preferredHeight: 22
            spacing: 2

            Repeater {
                model: 8

                Rectangle {
                    required property int index
                    readonly property real audioLevel: root.levels[index] ?? 0

                    anchors.verticalCenter: parent.verticalCenter
                    width: 3
                    radius: 0
                    height: audioLevel > 0.01 ? 3 + audioLevel * 19 : 3
                    color: root.accent
                    opacity: audioLevel > 0.01 ? 1.0 : 0.4

                    Behavior on height {
                        NumberAnimation {
                            duration: 45
                            easing.type: Easing.OutQuad
                        }
                    }
                    Behavior on opacity {
                        NumberAnimation {
                            duration: 120
                        }
                    }
                }
            }
        }

        Text {
            visible: !root.hasPlayer
            text: "No media"
            font.pixelSize: 11
            font.weight: Font.Medium
            color: root.foreground
            opacity: 0.5
        }

        // Track title with marquee
        Item {
            id: titleBox
            visible: root.hasPlayer

            Layout.preferredWidth: 80
            Layout.preferredHeight: 22
            clip: true

            Text {
                id: titleText

                anchors.verticalCenter: parent.verticalCenter
                text: root.player?.trackTitle || "Unknown"
                textFormat: Text.PlainText
                color: root.foreground
                font.pixelSize: 11
                font.weight: Font.Medium

                readonly property bool needsScroll: implicitWidth > titleBox.width

                function reset() {
                    marquee.stop();
                    x = needsScroll ? 0 : (titleBox.width - implicitWidth) / 2;
                    if (needsScroll && root.isPlaying)
                        marquee.start();
                }

                // callLater lets the new text width settle first
                onTextChanged: Qt.callLater(reset)
                onImplicitWidthChanged: Qt.callLater(reset)
                Component.onCompleted: Qt.callLater(reset)

                Connections {
                    target: root
                    function onIsPlayingChanged() {
                        Qt.callLater(titleText.reset);
                    }
                }

                SequentialAnimation {
                    id: marquee
                    loops: Animation.Infinite

                    PropertyAction {
                        target: titleText
                        property: "x"
                        value: 0
                    }
                    PauseAnimation {
                        duration: 2000
                    }
                    NumberAnimation {
                        target: titleText
                        property: "x"
                        to: -titleText.implicitWidth
                        duration: titleText.implicitWidth * 30
                    }
                    PropertyAction {
                        target: titleText
                        property: "x"
                        value: titleBox.width
                    }
                    NumberAnimation {
                        target: titleText
                        property: "x"
                        to: 0
                        duration: titleBox.width * 30
                    }
                }
            }
        }

        // Divider
        Rectangle {
            visible: root.hasPlayer
            Layout.preferredWidth: 1
            Layout.preferredHeight: 12
            color: Qt.alpha(root.foreground, 0.18)
        }

        // Controls
        RowLayout {
            visible: root.hasPlayer
            spacing: 2

            SkipButton {
                icon: "󰒮"
                enabled: root.player?.canGoPrevious ?? false
                onClicked: root.player.previous()
            }

            Rectangle {
                Layout.preferredWidth: 20
                Layout.preferredHeight: 20
                radius: 12
                color: playArea.containsMouse ? Qt.lighter(root.accent, 1.08) : root.accent
                scale: playArea.pressed ? 0.85 : (playArea.containsMouse ? 1.05 : 1.0)

                Behavior on scale {
                    NumberAnimation {
                        duration: 80
                    }
                }

                Text {
                    anchors.centerIn: parent
                    text: root.isPlaying ? "󰏤" : "󰐊"
                    font.pixelSize: 14
                    color: root.accentText
                }

                MouseArea {
                    id: playArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (root.player?.canTogglePlaying)
                            root.player.togglePlaying();
                    }
                }
            }

            SkipButton {
                icon: "󰒭"
                enabled: root.player?.canGoNext ?? false
                onClicked: root.player.next()
            }
        }

        // Progress bar
        Rectangle {
            visible: root.hasPlayer
            Layout.preferredWidth: 35
            Layout.preferredHeight: 4
            radius: 0
            color: Qt.alpha(root.foreground, 0.12)

            Rectangle {
                height: parent.height
                width: parent.width * root.progressPercent
                radius: 0
                color: root.accent

                Behavior on width {
                    NumberAnimation {
                        duration: 200
                    }
                }
            }
        }
    }
}
