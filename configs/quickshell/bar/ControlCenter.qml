import QtQuick
import Quickshell

PopupWindow {
    id: popup
    MatugenPalette {
        id: matugen
    }

    property Item anchorItem
    property string page: "main"

    anchor.item: anchorItem
    anchor.edges: Edges.Bottom
    anchor.gravity: Edges.Bottom
    anchor.margins.bottom: -10

    implicitWidth: 1000
    implicitHeight: 750

    color: "transparent"

    grabFocus: true

    Rectangle {
        anchors.fill: parent

        color: Qt.alpha(matugen.surface, 0.70)
        radius: 16

        border.width: 1
        border.color: Qt.alpha(matugen.outlineVariant, 0.12)

        Column {
            anchors.fill: parent
            anchors.margins: 16
            spacing: 10

            visible: popup.page === "main"

            Text {
                text: "Control Center"
                color: root.foreground
                font.pixelSize: 18
                font.bold: true
                bottomPadding: 6
            }

            StatsWidget {
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 600
                anchors.rightMargin: 10
                width: 100
                height: 100
                radius: 10
                icon: ""
                onClicked: Quickshell.execDetached(["kitty", "-e", "btop"])
            }

            StatsWidget {
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 475
                anchors.rightMargin: 10
                width: 100
                height: 100
                radius: 10
                icon: "󰾲"
                onClicked: Quickshell.execDetached(["kitty", "-e", "btop"])
            }

            StatsWidget {
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 350
                anchors.rightMargin: 10
                width: 100
                height: 100
                radius: 10
                icon: ""
                onClicked: Quickshell.execDetached(["kitty", "-e", "btop"])
            }
        }
    }

    component StatsWidget: Rectangle {
        id: stats

        property string icon
        property string label
        property string unit: "%"

        signal clicked

        height: 46
        radius: height / 4

        color: mouse.pressed ? matugen.primary : mouse.containsMouse ? Qt.alpha(matugen.primary, 0.75) : Qt.alpha(matugen.primary, 0.20)

        Behavior on color {
            ColorAnimation {
                duration: 120
            }
        }

        Row {
            anchors.centerIn: parent
            spacing: 10

            Text {
                text: icon
                color: root.foreground
                font.pixelSize: 18
                anchors.verticalCenter: parent.verticalCenter
            }

            Text {
                text: stats.label
                color: root.foreground
                font.pixelSize: 13
                anchors.verticalCenter: parent.verticalCenter
            }
        }

        MouseArea {
            id: mouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: button.clicked()
        }
    }
}
