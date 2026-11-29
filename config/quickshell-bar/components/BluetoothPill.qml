import Quickshell
import QtQuick
import QtQuick.Layouts
import Quickshell.Bluetooth

Rectangle {
  id: bluetoothPill
  property bool hovered: false
  property bool stateChangedRecently: false
  property int lastCount: -1

  readonly property var connectedDevices: {
    var list = [];
    for (var i = 0; i < Bluetooth.devices.values.length; i++) {
      var dev = Bluetooth.devices.values[i];
      if (dev.connected) list.push(dev);
    }
    return list;
  }

  readonly property bool isAdapterEnabled: Boolean(Bluetooth.defaultAdapter?.enabled)
  readonly property bool hasConnections: connectedDevices.length > 0

  readonly property string btIcon: {
    if (!isAdapterEnabled) return "󰂲";
    if (hasConnections) return "󰂱";
    return "󰂯";
  }

  onConnectedDevicesChanged: {
    if (lastCount !== -1 && lastCount !== connectedDevices.length) {
      stateChangedRecently = true;
      btChangeTimer.restart();
    }
    lastCount = connectedDevices.length;
  }

  Timer {
    id: btChangeTimer
    interval: 1000
    repeat: false
    onTriggered: bluetoothPill.stateChangedRecently = false
  }

  width: 34
  height: 34
  implicitWidth: 34
  implicitHeight: 34
  radius: 100
  color: hovered ? "#121212" : "#80121212"
  opacity: (!isAdapterEnabled && !hovered) ? 0.8 : 1.0
  border.width: 1
  border.color: (hovered || stateChangedRecently) ? "#e4e4e4" : "#33ffffff"

  Behavior on color { ColorAnimation { duration: 150; easing.type: Easing.OutCubic } }
  Behavior on border.color { ColorAnimation { duration: 150; easing.type: Easing.OutCubic } }
  Behavior on opacity { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }

  MouseArea {
    anchors.fill: parent
    hoverEnabled: true
    onContainsMouseChanged: bluetoothPill.hovered = containsMouse
    onClicked: Quickshell.execDetached(["adw-bluetooth"])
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
    text: bluetoothPill.btIcon
  }

  PopupWindow {
    id: tooltipPopup
    visible: bluetoothPill.hovered || tooltipContainer.opacity > 0.01
    color: "transparent"

    anchor.item: bluetoothPill
    anchor.edges: Edges.Bottom
    anchor.gravity: Edges.Bottom

    implicitWidth: tooltipContainer.targetWidth + 24
    implicitHeight: tooltipContainer.targetHeight + 28

    Rectangle {
      id: tooltipContainer
      readonly property real targetWidth: Math.max(190, tooltipCol.implicitWidth + 30)
      readonly property real targetHeight: tooltipCol.implicitHeight + 24

      anchors.horizontalCenter: parent.horizontalCenter
      y: bluetoothPill.hovered ? 13 : -13
      width: bluetoothPill.hovered ? targetWidth : Math.min(bluetoothPill.width * 0.7, targetWidth)
      height: bluetoothPill.hovered ? targetHeight : 14
      radius: bluetoothPill.hovered ? 12 : 100
      opacity: bluetoothPill.hovered ? 1 : 0
      scale: bluetoothPill.hovered ? 1.0 : 0.75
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
        opacity: bluetoothPill.hovered ? 1 : 0

        Behavior on opacity { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }

        Text {
          font { family: "SF Compact Display"; weight: 600; pixelSize: 13 }
          color: "#99e4e4e4"
          text: Bluetooth.defaultAdapter
                ? `${Bluetooth.defaultAdapter.name} (${connectedDevices.length} connected)`
                : "No Bluetooth Adapter"
        }

        Rectangle {
          Layout.fillWidth: true
          height: 1
          color: "#1affffff"
          visible: connectedDevices.length > 0
        }

        Repeater {
          model: connectedDevices

          RowLayout {
            required property BluetoothDevice modelData
            Layout.fillWidth: true
            spacing: 16

            Text {
              Layout.fillWidth: true
              font { family: "SF Compact Display"; weight: 600; pixelSize: 14 }
              color: "#e4e4e4"
              text: modelData.name
            }

            Text {
              visible: modelData.batteryAvailable
              font { family: "SF Compact Display"; weight: 600; pixelSize: 14 }
              color: "#e4e4e4"
              text: Math.round(modelData.battery * 100) + "%"
            }
          }
        }

        Text {
          visible: connectedDevices.length === 0
          font { family: "SF Compact Display"; weight: 600; pixelSize: 14 }
          color: "#80e4e4e4"
          text: "No devices connected"
        }
      }
    }
  }
}