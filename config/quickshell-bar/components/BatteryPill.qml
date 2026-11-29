import Quickshell
import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower

Rectangle {
  id: batteryPill
  property bool hovered: false

  readonly property var dev: UPower.displayDevice
  readonly property int percent: Math.round((dev?.percentage ?? 0) * 100)
  readonly property bool isCharging: dev?.state === UPowerDeviceState.Charging
  readonly property bool isFull: dev?.state === UPowerDeviceState.FullyCharged
  readonly property bool isPluggedIn: isCharging || isFull || dev?.state === UPowerDeviceState.PendingCharge

  readonly property var defaultIcons: ["󰂎", "󰁺", "󰁻", "󰁼", "󰁽", "󰁾", "󰁿", "󰂀", "󰂁", "󰂂", "󰁹"]
  readonly property var chargingIcons: ["󰢟", "󰢜", "󰂆", "󰂇", "󰂈", "󰢝", "󰂉", "󰢞", "󰂊", "󰂋", "󰂅"]

  readonly property string batteryIcon: {
    var idx = Math.min(10, Math.max(0, Math.floor(percent / 10)));
    return isCharging ? chargingIcons[idx] : defaultIcons[idx];
  }

  readonly property string statusLabel: {
    switch (dev?.state) {
      case UPowerDeviceState.Charging: return "Charging";
      case UPowerDeviceState.Discharging: return "Discharging";
      case UPowerDeviceState.FullyCharged: return "Fully Charged";
      case UPowerDeviceState.PendingCharge: return "Plugged In (Not Charging)";
      case UPowerDeviceState.PendingDischarge: return "Pending Discharge";
      case UPowerDeviceState.Empty: return "Empty";
      default: return "Unknown";
    }
  }

  function formatDuration(seconds) {
    if (!seconds || seconds <= 0) return "";
    var totalMins = Math.round(seconds / 60);
    var hrs = Math.floor(totalMins / 60);
    var mins = totalMins % 60;
    if (hrs > 0 && mins > 0) return hrs + "h " + mins + "m";
    if (hrs > 0) return hrs + "h";
    return mins + "m";
  }

  readonly property string timeRemainingText: {
    if (isCharging && dev?.timeToFull > 0) {
      return formatDuration(dev.timeToFull) + " until full";
    }
    if (dev?.state === UPowerDeviceState.Discharging && dev?.timeToEmpty > 0) {
      return formatDuration(dev.timeToEmpty) + " remaining";
    }
    return "";
  }

  width: 34
  height: 34
  implicitWidth: 34
  implicitHeight: 34
  radius: 100
  color: hovered ? "#121212" : "#80121212"
  border.width: 1
  border.color: (hovered || isCharging) ? "#e4e4e4" : "#33ffffff"

  Behavior on color { ColorAnimation { duration: 150; easing.type: Easing.OutCubic } }
  Behavior on border.color { ColorAnimation { duration: 150; easing.type: Easing.OutCubic } }

  MouseArea {
    anchors.fill: parent
    hoverEnabled: true
    onContainsMouseChanged: batteryPill.hovered = containsMouse
    onClicked: Quickshell.execDetached(["DAMX"])
    cursorShape: Qt.PointingHandCursor
  }

  Text {
    anchors.centerIn: parent
    font {
      family: "JetBrainsMono Nerd Font Propo"
      weight: 600
      pixelSize: 15
    }
    color: "#e4e4e4"
    text: batteryPill.batteryIcon
  }

  PopupWindow {
    id: tooltipPopup
    visible: batteryPill.hovered || tooltipContainer.opacity > 0.01
    color: "transparent"

    anchor.item: batteryPill
    anchor.edges: Edges.Bottom
    anchor.gravity: Edges.Bottom

    implicitWidth: tooltipContainer.targetWidth + 24
    implicitHeight: tooltipContainer.targetHeight + 28

    Rectangle {
      id: tooltipContainer
      readonly property real targetWidth: Math.max(220, tooltipCol.implicitWidth + 30)
      readonly property real targetHeight: tooltipCol.implicitHeight + 24

      anchors.horizontalCenter: parent.horizontalCenter
      y: batteryPill.hovered ? 13 : -13
      width: batteryPill.hovered ? targetWidth : Math.min(batteryPill.width * 0.7, targetWidth)
      height: batteryPill.hovered ? targetHeight : 14
      radius: batteryPill.hovered ? 12 : 100
      opacity: batteryPill.hovered ? 1 : 0
      scale: batteryPill.hovered ? 1.0 : 0.75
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
        opacity: batteryPill.hovered ? 1 : 0

        Behavior on opacity { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }

        RowLayout {
          Layout.fillWidth: true
          spacing: 12

          Text {
            Layout.fillWidth: true
            font { family: "SF Compact Display"; weight: 600; pixelSize: 13 }
            color: "#99e4e4e4"
            text: batteryPill.statusLabel
          }

          Text {
            font { family: "SF Compact Display"; weight: 600; pixelSize: 13 }
            color: "#99e4e4e4"
            text: batteryPill.percent + "%"
          }
        }

        Rectangle {
          Layout.fillWidth: true
          height: 1
          color: "#1affffff"
        }

        Rectangle {
          Layout.fillWidth: true
          height: 4
          radius: 2
          color: "#1affffff"

          Rectangle {
            width: parent.width * Math.min(1, Math.max(0, batteryPill.percent / 100))
            height: parent.height
            radius: 2
            color: "#e4e4e4"

            Behavior on width { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
          }
        }

        RowLayout {
          visible: batteryPill.timeRemainingText !== ""
          Layout.fillWidth: true
          spacing: 16

          Text {
            Layout.fillWidth: true
            font { family: "SF Compact Display"; weight: 600; pixelSize: 13 }
            color: "#80e4e4e4"
            text: batteryPill.isCharging ? "Time to Full" : "Time Left"
          }

          Text {
            font { family: "SF Compact Display"; weight: 600; pixelSize: 13 }
            color: "#e4e4e4"
            text: batteryPill.timeRemainingText
          }
        }

        RowLayout {
          visible: (batteryPill.dev?.changeRate ?? 0) > 0
          Layout.fillWidth: true
          spacing: 16

          Text {
            Layout.fillWidth: true
            font { family: "SF Compact Display"; weight: 600; pixelSize: 13 }
            color: "#80e4e4e4"
            text: batteryPill.isCharging ? "Charge Rate" : "Power Draw"
          }

          Text {
            font { family: "JetBrainsMono Nerd Font Propo"; weight: 600; pixelSize: 12 }
            color: "#e4e4e4"
            text: (batteryPill.dev?.changeRate ?? 0).toFixed(1) + " W"
          }
        }

        RowLayout {
          Layout.fillWidth: true
          spacing: 16

          Text {
            Layout.fillWidth: true
            font { family: "SF Compact Display"; weight: 600; pixelSize: 13 }
            color: "#80e4e4e4"
            text: "Power Source"
          }

          Text {
            font { family: "SF Compact Display"; weight: 600; pixelSize: 13 }
            color: "#e4e4e4"
            text: batteryPill.isPluggedIn ? "AC Adapter" : "Battery"
          }
        }
      }
    }
  }
}