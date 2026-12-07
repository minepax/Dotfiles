import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts

Rectangle {
  id: weatherPill
  property bool hovered: false
  property bool recentlyUpdated: false
  property string weatherText: "󰖙  --°C"
  property string weatherTooltip: "Loading weather..."

  implicitHeight: 34
  implicitWidth: weatherTextObj.implicitWidth + 28
  color: hovered ? "#121212" : "#80121212"
  radius: 100
  border.width: 1
  border.color: (hovered || recentlyUpdated) ? "#e4e4e4" : "#33ffffff"

  Behavior on color { ColorAnimation { duration: 150; easing.type: Easing.OutCubic } }
  Behavior on border.color { ColorAnimation { duration: 150; easing.type: Easing.OutCubic } }
  Behavior on implicitWidth { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }

  Timer {
    id: updatePulseTimer
    interval: 1000
    repeat: false
    onTriggered: weatherPill.recentlyUpdated = false
  }

  Process {
    id: weatherProc
    command: ["bash", "-c", "~/.config/quickshell-bar/scripts/weather.sh"]
    running: true

    stdout: SplitParser {
      onRead: data => {
        try {
          var parsed = JSON.parse(data);
          if (parsed.text) weatherPill.weatherText = parsed.text;
          if (parsed.tooltip) weatherPill.weatherTooltip = parsed.tooltip;
          weatherPill.recentlyUpdated = true;
          updatePulseTimer.restart();
        } catch (e) {
          weatherPill.weatherText = "󰤭  N/A";
          weatherPill.weatherTooltip = "Failed to parse weather data";
        }
      }
    }
  }

  Process {
    id: switcherProc
    command: ["bash", "-c", "~/.local/bin/rofi-weather-location-switcher.sh"]
    onExited: {
      weatherProc.running = true;
    }
  }

  Timer {
    interval: 1800000
    running: true
    repeat: true
    onTriggered: weatherProc.running = true
  }

  MouseArea {
    anchors.fill: parent
    hoverEnabled: true
    onContainsMouseChanged: weatherPill.hovered = containsMouse
    onClicked: switcherProc.running = true
    cursorShape: Qt.PointingHandCursor
  }

  Text {
    id: weatherTextObj
    anchors.centerIn: parent
    font {
      family: "SF Compact Display"
      weight: 600
      pixelSize: 14
    }
    color: "#e4e4e4"
    text: weatherPill.weatherText
  }

  PopupWindow {
    id: tooltipPopup
    visible: weatherPill.hovered || tooltipContainer.opacity > 0.01
    color: "transparent"

    anchor.item: weatherPill
    anchor.edges: Edges.Bottom
    anchor.gravity: Edges.Bottom

    implicitWidth: tooltipContainer.targetWidth + 24
    implicitHeight: tooltipContainer.targetHeight + 28

    Rectangle {
      id: tooltipContainer
      readonly property real targetWidth: Math.max(170, tooltipCol.implicitWidth + 30)
      readonly property real targetHeight: tooltipCol.implicitHeight + 24

      anchors.horizontalCenter: parent.horizontalCenter
      y: weatherPill.hovered ? 13 : -13
      width: weatherPill.hovered ? targetWidth : Math.min(weatherPill.width * 0.7, targetWidth)
      height: weatherPill.hovered ? targetHeight : 14
      radius: weatherPill.hovered ? 12 : 100
      opacity: weatherPill.hovered ? 1 : 0
      scale: weatherPill.hovered ? 1.0 : 0.75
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
        spacing: 6
        opacity: weatherPill.hovered ? 1 : 0

        Behavior on opacity { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }

        Text {
          font { family: "SF Compact Display"; weight: 600; pixelSize: 13 }
          color: "#99e4e4e4"
          text: "Weather"
        }

        Rectangle {
          Layout.fillWidth: true
          height: 1
          color: "#1affffff"
        }

        Text {
          font { family: "SF Compact Display"; weight: 600; pixelSize: 14 }
          color: "#e4e4e4"
          text: weatherPill.weatherTooltip
        }
      }
    }
  }
}
