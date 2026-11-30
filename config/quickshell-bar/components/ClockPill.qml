import Quickshell
import QtQuick
import QtQuick.Layouts

Rectangle {
  id: clockPill
  // anchors.horizontalCenter: parent.horizontalCenter
  property bool hovered: false

  SystemClock {
    id: clock
    precision: SystemClock.Seconds
  }

  readonly property string timezoneLabel: {
    var tz = Qt.formatDateTime(clock.date, "t");
    return tz && tz.trim().length > 0 ? tz : "Local";
  }

  implicitHeight: 34
  implicitWidth: clockText.implicitWidth + 30
  color: hovered ? "#121212" : "#80121212"
  radius: 100
  border.width: 1
  border.color: hovered ? "#e4e4e4" : "#33ffffff"

  Behavior on color { ColorAnimation { duration: 150; easing.type: Easing.OutCubic } }
  Behavior on border.color { ColorAnimation { duration: 150; easing.type: Easing.OutCubic } }
  Behavior on implicitWidth { NumberAnimation { duration: 100; easing.type: Easing.OutCubic } }

  MouseArea {
    anchors.fill: parent
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    hoverEnabled: true
    onContainsMouseChanged: clockPill.hovered = containsMouse
    onClicked: mouse => {
      if (mouse.button === Qt.LeftButton) {
        Quickshell.execDetached(["gnome-clocks"]);
      } else if (mouse.button === Qt.RightButton) {
        Quickshell.execDetached(["gnome-calendar"]);
      }
    }
    cursorShape: Qt.PointingHandCursor
  }

  Text {
    id: clockText
    anchors.centerIn: parent
    font {
      family: "SF Compact Display"
      weight: 600
      pixelSize: 14
    }
    color: "#e4e4e4"
    text: Qt.formatDateTime(clock.date, "hh:mm:ss A")
  }

  PopupWindow {
    id: tooltipPopup
    visible: clockPill.hovered || tooltipContainer.opacity > 0.01
    color: "transparent"

    anchor.item: clockPill
    anchor.edges: Edges.Bottom
    anchor.gravity: Edges.Bottom

    implicitWidth: tooltipContainer.targetWidth + 24
    implicitHeight: tooltipContainer.targetHeight + 28

    Rectangle {
      id: tooltipContainer
      readonly property real targetWidth: Math.max(220, tooltipCol.implicitWidth + 30)
      readonly property real targetHeight: tooltipCol.implicitHeight + 24

      anchors.horizontalCenter: parent.horizontalCenter
      y: clockPill.hovered ? 13 : -13
      width: clockPill.hovered ? targetWidth : Math.min(clockPill.width * 0.9, targetWidth)
      height: clockPill.hovered ? targetHeight : clockPill.implicitHeight
      radius: clockPill.hovered ? 12 : 100
      opacity: clockPill.hovered ? 1 : 0
      scale: clockPill.hovered ? 1.0 : 0.5
      transformOrigin: Item.Top
      clip: true

      color: "#121212"
      border.width: 1
      border.color: "#33ffffff"

      Behavior on y { NumberAnimation { duration: 250; easing.type: Easing.OutBack } }
      Behavior on width { NumberAnimation { duration: 250; easing.type: Easing.OutQuint } }
      Behavior on height { NumberAnimation { duration: 250; easing.type: Easing.OutQuint } }
      Behavior on scale { NumberAnimation { duration: 250; easing.type: Easing.OutBack } }
      Behavior on radius { NumberAnimation { duration: 150; easing.type: Easing.OutCirc } }
      Behavior on opacity { NumberAnimation { duration: 250; easing.type: Easing.OutBack } }

      ColumnLayout {
        id: tooltipCol
        anchors.centerIn: parent
        width: tooltipContainer.targetWidth - 30
        spacing: 8
        opacity: clockPill.hovered ? 1 : 0

        Behavior on opacity { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }

        RowLayout {
          Layout.fillWidth: true
          spacing: 12

          Text {
            Layout.fillWidth: true
            font { family: "SF Compact Display"; weight: 600; pixelSize: 13 }
            color: "#99e4e4e4"
            text: Qt.formatDateTime(clock.date, "dddd")
          }

          Text {
            font { family: "JetBrainsMono Nerd Font Propo"; weight: 600; pixelSize: 12 }
            color: "#99e4e4e4"
            text: clockPill.timezoneLabel
          }
        }

        Rectangle {
          Layout.fillWidth: true
          height: 1
          color: "#1affffff"
        }

        Text {
          Layout.fillWidth: true
          font { family: "SF Compact Display"; weight: 600; pixelSize: 14 }
          color: "#e4e4e4"
          text: Qt.formatDateTime(clock.date, "MMMM d, yyyy")
        }

        RowLayout {
          Layout.fillWidth: true
          spacing: 12

          Text {
            font { family: "SF Compact Display"; weight: 600; pixelSize: 12 }
            color: "#80e4e4e4"
            text: "Left: Clock"
          }

          Text {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignRight
            font { family: "SF Compact Display"; weight: 600; pixelSize: 12 }
            color: "#80e4e4e4"
            text: "Right: Calendar"
          }
        }
      }
    }
  }
}