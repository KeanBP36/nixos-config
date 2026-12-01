import QtQuick
import Quickshell
import Quickshell.Io

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: root

        required property var modelData
        screen: modelData

        // =========================
        // THEME
        // =========================

        FileView {
            id: paletteFile
            path: "/home/keanbp/.config/quickshell/generated/colors.json"
            blockLoading: true
            watchChanges: true
            onFileChanged: reload()
        }

        readonly property var matugenColors: {
            try {
                const data = paletteFile.text()
                return data.length > 0 ? JSON.parse(data) : ({})
            } catch (error) {
                console.warn("Could not load Matugen palette:", error)
                return ({})
            }
        }

        readonly property color background:
            matugenColors.surface || matugenColors.background || "#110d11"
        readonly property color barBackground: Qt.alpha(background, 0.70)
        readonly property color foreground:
            matugenColors.foreground || "#4c444c"
        readonly property color highlight:
            matugenColors.primary || "#1f1a1f"
        readonly property color urgent:
            matugenColors.error || "#f28c9a"

        // =========================
        // BAR WINDOW
        // =========================

        anchors {
            top: true
            left: true
            right: true
        }

        implicitHeight: 44
        color: "transparent"

        // =========================
        // FLOATING PILL
        // =========================

        Rectangle {
            id: pill

            anchors.fill: parent
            anchors.topMargin: 4
            anchors.bottomMargin: 0
            anchors.leftMargin: 8 
            anchors.rightMargin: 8 

            radius: height / 2
            color: root.barBackground

            border.width: 1
            border.color: Qt.alpha(root.foreground, 0.12)

            // =========================
            // WORKSPACES
            // =========================

            Workspaces {
                anchors.left: parent.left
                anchors.leftMargin: 20
                anchors.verticalCenter: parent.verticalCenter

                screen: root.screen
                foreground: root.foreground
                highlight: root.highlight
                urgent: root.urgent
            }

            // =========================
            // CLOCK
            // =========================

            Rectangle { 
                id: clockbutton
                                
                anchors.centerIn: parent

                width: 67
                height: 28
                radius: width / 1

                property bool hovered: false
                property bool controlcenter: false

                color: clockbutton.controlcenter
                    ? root.highlight
                    : clockbutton.hovered
                        ? Qt.alpha(root.highlight, 0.45)
                        : "transparent"
                Behavior on color { ColorAnimation { duration: 120 } }

                Text {
                id: clockText
                
                anchors.centerIn: parent

                color: root.foreground
                font.pixelSize: 15
                font.bold: true

                text: Qt.formatTime(new Date(), "HH:mm")

                Timer {
                    interval: 1000
                    running: true
                    repeat: true
                    onTriggered: clockText.text = Qt.formatTime(new Date(), "HH:mm")
                }
            }


                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor

                    onEntered: clockbutton.hovered = true
                    onExited: clockbutton.hovered = false
                    onClicked: clockbutton.controlcenter = !clockbutton.controlcenter

                }                

            }

            // =========================
            // CONTROL BUTTON
            // =========================

            Rectangle {
                id: controlButton

                anchors.right: parent.right
                anchors.rightMargin: 18
                anchors.verticalCenter: parent.verticalCenter

                width: 28
                height: 28
                radius: width / 2

                property bool panelOpen: false
                property bool hovered: false

                color: panelOpen
                    ? root.highlight
                    : hovered
                        ? Qt.alpha(root.highlight, 0.45)
                        : "transparent"

                Behavior on color { ColorAnimation { duration: 120 } }

                Text {
                    anchors.centerIn: parent
                    text: "  "
                    color: root.foreground
                    font.pixelSize: 18
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor

                    onEntered: controlButton.hovered = true
                    onExited: controlButton.hovered = false
                    onClicked: controlButton.panelOpen = !controlButton.panelOpen
                }
            }

            // =========================
            // MEDIA PLAYER + VISUALIZER
            // =========================

            MusicWidget {
                anchors.right: controlButton.left
                anchors.rightMargin: 12
                anchors.verticalCenter: parent.verticalCenter

                foreground: root.foreground
                accent: root.highlight
                accentText: root.background
            }

            // =========================
            // CONTROL PANEL
            // =========================

            ControlPanel {
                id: controlPanel

                anchorItem: controlButton
                visible: controlButton.panelOpen

                onVisibleChanged: {
                    if (!visible)
                        controlButton.panelOpen = false
                }
            }

            // =========================
            // CONTROLCENTER
            // =========================
            ControlCenter {
                id: controlcenter

                anchorItem: clockbutton
                visible: clockbutton.controlcenter

                onVisibleChanged: {
                    if (!visible)
                        clockbutton.controlcenter = false
                }
            }
        }
    }
}
