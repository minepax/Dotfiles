import QtQuick
import Quickshell.Hyprland

Item {
  id: workspacesPill
  implicitWidth: workspacesRow.implicitWidth
  implicitHeight: 34

  Row {
    id: workspacesRow
    anchors.centerIn: parent
    spacing: 8

    Repeater {
      model: Hyprland.workspaces

      Rectangle {
        required property var modelData
        property var hyprlandWorkspace: modelData

        implicitWidth: hyprlandWorkspace.focused ? 70 : 34
        implicitHeight: 34
        radius: 100
        color: hyprlandWorkspace.focused ? "#121212" : "#80121212"
        border.width: 1
        border.color: hyprlandWorkspace.focused ? "#e4e4e4" : "#33ffffff"
        visible: hyprlandWorkspace.id > 0

        Behavior on color { ColorAnimation { duration: 150; easing.type: Easing.OutCubic } }
        Behavior on border.color { ColorAnimation { duration: 150; easing.type: Easing.OutCubic } }
        Behavior on implicitWidth { NumberAnimation { duration: 100; easing.type: Easing.OutCubic } }

        Text {
          anchors.centerIn: parent
          font {
            family: "SF Compact Display"
            weight: 600
            pixelSize: 14
          }
          color: hyprlandWorkspace.focused ? "#e4e4e4" : "transparent"
          text: hyprlandWorkspace.id

          Behavior on color {
            ColorAnimation { duration: 100; easing.type: Easing.OutQuint }
          }
        }

        MouseArea {
          anchors.fill: parent
          hoverEnabled: true
          cursorShape: Qt.PointingHandCursor
          onClicked: Hyprland.dispatch("hl.dsp.focus({ workspace = " + hyprlandWorkspace.id + " })")
        }
      }
    }
  }
}