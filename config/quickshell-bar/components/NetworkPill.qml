import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts

Rectangle {
  id: networkPill
  property bool hovered: false
  property bool statusChangedRecently: false
  property string lastSeenType: ""

  property string connType: "disconnected"
  property string essid: ""
  property int signalStrength: 0
  property string ipAddress: ""
  property string deviceName: ""
  property string frequency: ""

  readonly property string activeIcon: {
    if (connType === "ethernet") return "";
    if (connType === "disconnected") return "󰤭";
    if (signalStrength >= 75) return "󰤨";
    if (signalStrength >= 50) return "󰤥";
    if (signalStrength >= 25) return "󰤢";
    return "󰤟";
  }

  onConnTypeChanged: {
    if (lastSeenType !== "" && lastSeenType !== connType) {
      statusChangedRecently = true;
      netChangeTimer.restart();
    }
    lastSeenType = connType;
  }

  Timer {
    id: netChangeTimer
    interval: 1000
    repeat: false
    onTriggered: networkPill.statusChangedRecently = false
  }

  width: 34
  height: 34
  implicitWidth: 34
  implicitHeight: 34
  radius: 100
  color: hovered ? "#121212" : "#80121212"
  border.width: 1
  border.color: (hovered || statusChangedRecently ? "#e4e4e4" : "#33ffffff")

  Behavior on color { ColorAnimation { duration: 150; easing.type: Easing.OutCubic } }
  Behavior on border.color { ColorAnimation { duration: 150; easing.type: Easing.OutCubic } }

  Process {
    id: netStatusProc
    command: [
      "bash", "-c",
      "active=$(nmcli -t -f DEVICE,TYPE,STATE,CONNECTION dev | grep ':connected:' | head -n1); " +
      "if [ -z \"$active\" ]; then echo 'disconnected|||||'; exit 0; fi; " +
      "dev=$(echo \"$active\" | cut -d: -f1); " +
      "type=$(echo \"$active\" | cut -d: -f2); " +
      "conn=$(echo \"$active\" | cut -d: -f4); " +
      "ip=$(nmcli -g IP4.ADDRESS dev show \"$dev\" 2>/dev/null | head -n1 | cut -d/ -f1); " +
      "if [ \"$type\" = 'wifi' ]; then " +
      "  wifi_info=$(nmcli -t -f IN-USE,SIGNAL,FREQ dev wifi list ifname \"$dev\" 2>/dev/null | grep '^\\*:' | head -n1); " +
      "  sig=$(echo \"$wifi_info\" | cut -d: -f2); " +
      "  freq=$(echo \"$wifi_info\" | cut -d: -f3); " +
      "  echo \"wifi|$conn|${sig:-0}|$ip|$dev|$freq\"; " +
      "else " +
      "  echo \"ethernet|$conn|100|$ip|$dev|\"; " +
      "fi"
    ]
    running: true

    stdout: SplitParser {
      onRead: data => {
        var parts = data.trim().split("|");
        if (parts.length >= 6) {
          networkPill.connType = parts[0] || "disconnected";
          networkPill.essid = parts[1] || "";
          networkPill.signalStrength = parseInt(parts[2]) || 0;
          networkPill.ipAddress = parts[3] || "No IP";
          networkPill.deviceName = parts[4] || "";
          networkPill.frequency = parts[5] || "";
        }
      }
    }
  }

  Timer {
    interval: 5000
    running: true
    repeat: true
    onTriggered: netStatusProc.running = true
  }

  MouseArea {
    anchors.fill: parent
    hoverEnabled: true
    onContainsMouseChanged: {
      networkPill.hovered = containsMouse;
      if (containsMouse) netStatusProc.running = true;
    }
    onClicked: Quickshell.execDetached(["nmrs"])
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
    text: networkPill.activeIcon
  }

  PopupWindow {
    id: tooltipPopup
    visible: networkPill.hovered || tooltipContainer.opacity > 0.01
    color: "transparent"

    anchor.item: networkPill
    anchor.edges: Edges.Bottom
    anchor.gravity: Edges.Bottom

    implicitWidth: tooltipContainer.targetWidth + 24
    implicitHeight: tooltipContainer.targetHeight + 28

    Rectangle {
      id: tooltipContainer
      readonly property real targetWidth: Math.max(220, tooltipCol.implicitWidth + 30)
      readonly property real targetHeight: tooltipCol.implicitHeight + 24

      anchors.horizontalCenter: parent.horizontalCenter
      y: networkPill.hovered ? 13 : -13
      width: networkPill.hovered ? targetWidth : Math.min(networkPill.width * 0.7, targetWidth)
      height: networkPill.hovered ? targetHeight : 14
      radius: networkPill.hovered ? 12 : 100
      opacity: networkPill.hovered ? 1 : 0
      scale: networkPill.hovered ? 1.0 : 0.75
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
        opacity: networkPill.hovered ? 1 : 0

        Behavior on opacity { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }

        RowLayout {
          Layout.fillWidth: true
          spacing: 12

          Text {
            Layout.fillWidth: true
            font { family: "SF Compact Display"; weight: 600; pixelSize: 13 }
            color: "#99e4e4e4"
            text: {
              if (networkPill.connType === "wifi") return "Wi-Fi (" + networkPill.deviceName + ")";
              if (networkPill.connType === "ethernet") return "Ethernet (" + networkPill.deviceName + ")";
              return "Network";
            }
          }

          Text {
            visible: networkPill.connType === "wifi"
            font { family: "SF Compact Display"; weight: 600; pixelSize: 13 }
            color: "#99e4e4e4"
            text: networkPill.signalStrength + "%"
          }
        }

        Rectangle {
          Layout.fillWidth: true
          height: 1
          color: "#1affffff"
          visible: networkPill.connType !== "disconnected"
        }

        ColumnLayout {
          visible: networkPill.connType !== "disconnected"
          Layout.fillWidth: true
          spacing: 6

          RowLayout {
            Layout.fillWidth: true
            spacing: 12

            Text {
              Layout.fillWidth: true
              font { family: "SF Compact Display"; weight: 600; pixelSize: 14 }
              color: "#e4e4e4"
              text: networkPill.essid
            }

            Text {
              visible: networkPill.frequency !== ""
              font { family: "SF Compact Display"; weight: 600; pixelSize: 12 }
              color: "#80e4e4e4"
              text: networkPill.frequency
            }
          }

          Rectangle {
            visible: networkPill.connType === "wifi"
            Layout.fillWidth: true
            height: 4
            radius: 2
            color: "#1affffff"

            Rectangle {
              width: parent.width * Math.min(1, Math.max(0, networkPill.signalStrength / 100))
              height: parent.height
              radius: 2
              color: "#e4e4e4"

              Behavior on width { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
            }
          }

          RowLayout {
            Layout.fillWidth: true
            spacing: 16

            Text {
              Layout.fillWidth: true
              font { family: "SF Compact Display"; weight: 600; pixelSize: 13 }
              color: "#80e4e4e4"
              text: "IPv4 Address"
            }

            Text {
              font { family: "JetBrainsMono Nerd Font Propo"; weight: 600; pixelSize: 12 }
              color: "#e4e4e4"
              text: networkPill.ipAddress
            }
          }
        }

        Text {
          visible: networkPill.connType === "disconnected"
          font { family: "SF Compact Display"; weight: 600; pixelSize: 14 }
          color: "#80e4e4e4"
          text: "No active connection"
        }
      }
    }
  }
}