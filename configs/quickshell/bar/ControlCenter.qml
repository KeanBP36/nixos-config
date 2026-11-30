import QtQuick
import Quickshell

PopupWindow {
    id: popup

    property Item anchorItem

    anchor.item: anchorItem
    anchor.edges: Edges.Bottom
    anchor.gravity: Edges.Bottom

    implicitWidth: 400
    implicitHeight: 300

    color: "transparent"
    grabFocus: true

    Rectangle {
        anchors.fill: parent
        color: "red"
        radius: 16
    }
}
