import Quickshell
import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Pipewire

Rectangle {
  id: volumePill
  property bool hovered: false
  property bool recentlyAdjusted: false
  property int lastSeenPercent: -1
  property bool lastSeenMuted: false

  readonly property var sink: Pipewire.defaultAudioSink
  readonly property var audio: sink?.audio
  readonly property bool isMuted: Boolean(audio?.muted)
  readonly property real rawVolume: audio?.volume ?? 0
  readonly property int percent: Math.round(rawVolume * 100)

  readonly property string volumeIcon: {
    if (isMuted) return "󰝟";
    if (percent < 34) return "󰕿";
    if (percent < 67) return "󰖀";
    return "󰕾";
  }

  readonly property string deviceLabel: {
    if (!sink) return "No Audio Output";
    return sink.description || sink.name || "Default Output";
  }

  PwObjectTracker {
    objects: Pipewire.defaultAudioSink ? [Pipewire.defaultAudioSink] : []
  }

  onPercentChanged: {
    if (lastSeenPercent !== -1 && lastSeenPercent !== percent) {
      recentlyAdjusted = true;
      feedbackTimer.restart();
    }
    lastSeenPercent = percent;
  }

  onIsMutedChanged: {
    if (lastSeenMuted !== isMuted) {
      recentlyAdjusted = true;
      feedbackTimer.restart();
    }
    lastSeenMuted = isMuted;
  }

  Timer {
    id: feedbackTimer
    interval: 1000
    repeat: false
    onTriggered: volumePill.recentlyAdjusted = false
  }

  width: 34
  height: 34
  implicitWidth: 34
  implicitHeight: 34
  radius: 100
  color: hovered ? "#121212" : "#80121212"
  border.width: 1
  border.color: (hovered || recentlyAdjusted || isMuted) ? "#e4e4e4" : "#33ffffff"

  Behavior on color { ColorAnimation { duration: 150; easing.type: Easing.OutCubic } }
  Behavior on border.color { ColorAnimation { duration: 150; easing.type: Easing.OutCubic } }

  MouseArea {
    anchors.fill: parent
    hoverEnabled: true
    onContainsMouseChanged: volumePill.hovered = containsMouse
    onClicked: Quickshell.execDetached(["pwvucontrol"])
    onWheel: wheel => {
      if (!volumePill.audio) return;
      var step = 0.05;
      var delta = wheel.angleDelta.y > 0 ? step : -step;
      var nextVol = Math.min(1.0, Math.max(0.0, volumePill.audio.volume + delta));
      volumePill.audio.volume = nextVol;
      volumePill.recentlyAdjusted = true;
      feedbackTimer.restart();
    }
    cursorShape: Qt.PointingHandCursor
  }

  Text {
    anchors.centerIn: parent
    font {
      family: "JetBrainsMono Nerd Font Propo"
      weight: 600
      pixelSize: 15
    }
    color: volumePill.isMuted ? "#99e4e4e4" : "#e4e4e4"
    text: volumePill.volumeIcon
  }

  PopupWindow {
    id: tooltipPopup
    visible: volumePill.hovered || tooltipContainer.opacity > 0.01
    color: "transparent"

    anchor.item: volumePill
    anchor.edges: Edges.Bottom
    anchor.gravity: Edges.Bottom

    implicitWidth: tooltipContainer.targetWidth + 24
    implicitHeight: tooltipContainer.targetHeight + 28

    Rectangle {
      id: tooltipContainer
      readonly property real targetWidth: Math.max(220, tooltipCol.implicitWidth + 30)
      readonly property real targetHeight: tooltipCol.implicitHeight + 24

      anchors.horizontalCenter: parent.horizontalCenter
      y: volumePill.hovered ? 13 : -13
      width: volumePill.hovered ? targetWidth : Math.min(volumePill.width * 0.7, targetWidth)
      height: volumePill.hovered ? targetHeight : 14
      radius: volumePill.hovered ? 12 : 100
      opacity: volumePill.hovered ? 1 : 0
      scale: volumePill.hovered ? 1.0 : 0.75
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
      Behavior on opacity { NumberAnimation { duration: 250; easing.type: Easing.OutQuint } }

      ColumnLayout {
        id: tooltipCol
        anchors.centerIn: parent
        width: tooltipContainer.targetWidth - 30
        spacing: 8
        opacity: volumePill.hovered ? 1 : 0

        Behavior on opacity { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }

        RowLayout {
          Layout.fillWidth: true
          spacing: 12

          Text {
            Layout.fillWidth: true
            font { family: "SF Compact Display"; weight: 600; pixelSize: 13 }
            color: "#99e4e4e4"
            text: volumePill.isMuted ? "Audio (Muted)" : "Audio"
          }

          Text {
            font { family: "SF Compact Display"; weight: 600; pixelSize: 13 }
            color: "#99e4e4e4"
            text: volumePill.percent + "%"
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
            width: parent.width * Math.min(1, Math.max(0, volumePill.isMuted ? 0 : volumePill.rawVolume))
            height: parent.height
            radius: 2
            color: "#e4e4e4"

            Behavior on width { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
          }
        }

        RowLayout {
          Layout.fillWidth: true
          spacing: 16

          Text {
            font { family: "SF Compact Display"; weight: 600; pixelSize: 13 }
            color: "#80e4e4e4"
            text: "Output"
          }

          Text {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignRight
            elide: Text.ElideRight
            font { family: "SF Compact Display"; weight: 600; pixelSize: 13 }
            color: "#e4e4e4"
            text: volumePill.deviceLabel
          }
        }

        RowLayout {
          Layout.fillWidth: true
          spacing: 16

          Text {
            Layout.fillWidth: true
            font { family: "SF Compact Display"; weight: 600; pixelSize: 13 }
            color: "#80e4e4e4"
            text: "Status"
          }

          Text {
            font { family: "SF Compact Display"; weight: 600; pixelSize: 13 }
            color: "#e4e4e4"
            text: volumePill.isMuted ? "Muted" : "Active"
          }
        }
      }
    }
  }
}