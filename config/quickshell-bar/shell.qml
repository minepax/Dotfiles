import Quickshell
import QtQuick
import QtQuick.Layouts
import "components"

PanelWindow {
  id: barWindow
  anchors {
    top: true
    left: true
    right: true
  }
  margins {
    top: 12
    left: 12
    right: 12
  }
  color: "transparent"
  implicitHeight: barItems.implicitHeight

  Item {
    id: barItems
    anchors.fill: parent
    implicitHeight: centerClock.implicitHeight

    // Left: 5 circular workspace blobs
    WorkspacesPill {
      id: leftWorkspaces
      anchors.verticalCenter: parent.verticalCenter
    }

    // Center: Clock locked to exact horizontal center
    ClockPill {
      id: centerClock
      anchors {
        horizontalCenter: parent.horizontalCenter
        verticalCenter: parent.verticalCenter
      }
    }

    // Left of Clock (ready for later): Media / MPRIS pill
    MediaPill {
      id: centerMedia
      anchors {
        left: centerClock.right
        leftMargin: 8
        verticalCenter: parent.verticalCenter
      }
    }

    // Right of Clock: Weather pill scoots cleanly beside ClockPill
    WeatherPill {
      id: centerWeather
      anchors {
        right: centerClock.left
        rightMargin: 8
        verticalCenter: parent.verticalCenter
      }
    }

    // Right: 4 circular system tray bubbles
    RowLayout {
      id: rightTray
      anchors {
        right: parent.right
        verticalCenter: parent.verticalCenter
      }
      spacing: 8

      BluetoothPill {}
      VolumePill {}
      BatteryPill {}
      NetworkPill {}
    }
  }
}