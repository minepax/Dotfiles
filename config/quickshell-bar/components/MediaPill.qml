import Quickshell
import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Mpris

Rectangle {
  id: mediaPill
  property bool hovered: false

  // Pick the currently playing MPRIS player, or fall back to the first available player
  readonly property var activePlayer: {
    var players = Mpris.players.values;
    if (!players || players.length === 0) return null;
    for (var i = 0; i < players.length; i++) {
      if (players[i].playbackState === MprisPlaybackState.Playing) {
        return players[i];
      }
    }
    return players[0];
  }

  readonly property bool hasPlayer: activePlayer !== null
  readonly property bool isPlaying: activePlayer?.playbackState === MprisPlaybackState.Playing
  readonly property string trackTitle: activePlayer?.trackTitle || "Unknown Track"
  readonly property string trackArtist: activePlayer?.trackArtist || ""
  readonly property string trackAlbum: activePlayer?.trackAlbum || ""
  readonly property string playerName: activePlayer?.identity || "Media"

  visible: hasPlayer
  implicitHeight: 34
  implicitWidth: hasPlayer ? Math.min(220, mediaRow.implicitWidth + 28) : 0
  color: hovered ? "#121212" : "#80121212"
  radius: 100
  border.width: 1
  border.color: hovered ? "#e4e4e4" : "#33ffffff"
  clip: true

  Behavior on color { ColorAnimation { duration: 150; easing.type: Easing.OutCubic } }
  Behavior on border.color { ColorAnimation { duration: 150; easing.type: Easing.OutCubic } }
  Behavior on implicitWidth { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }

  MouseArea {
    anchors.fill: parent
    acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
    hoverEnabled: true
    onContainsMouseChanged: mediaPill.hovered = containsMouse
    onClicked: mouse => {
      if (!mediaPill.activePlayer) return;
      if (mouse.button === Qt.LeftButton) {
        mediaPill.activePlayer.togglePlaying();
      } else if (mouse.button === Qt.MiddleButton) {
        mediaPill.activePlayer.next();
      } else if (mouse.button === Qt.RightButton) {
        mediaPill.activePlayer.previous();
      }
    }
    cursorShape: Qt.PointingHandCursor
  }

  RowLayout {
    id: mediaRow
    anchors.centerIn: parent
    width: Math.min(192, implicitWidth)
    spacing: 8

    Text {
      font {
        family: "JetBrainsMono Nerd Font Propo"
        weight: 600
        pixelSize: 13
      }
      color: mediaPill.isPlaying ? "#e4e4e4" : "#99e4e4e4"
      text: mediaPill.isPlaying ? "󰏤" : "󰐊"
    }

    Text {
      Layout.fillWidth: true
      elide: Text.ElideRight
      font {
        family: "SF Compact Display"
        weight: 600
        pixelSize: 14
      }
      color: mediaPill.isPlaying ? "#e4e4e4" : "#b3e4e4e4"
      text: mediaPill.trackTitle
    }
  }

  // Droplet-Style Dropdown Popup matching your other pills
  PopupWindow {
    id: tooltipPopup
    visible: mediaPill.hasPlayer && (mediaPill.hovered || tooltipContainer.opacity > 0.01)
    color: "transparent"

    anchor.item: mediaPill
    anchor.edges: Edges.Bottom
    anchor.gravity: Edges.Bottom

    implicitWidth: tooltipContainer.targetWidth + 24
    implicitHeight: tooltipContainer.targetHeight + 28

    Rectangle {
      id: tooltipContainer
      readonly property real targetWidth: Math.max(240, tooltipCol.implicitWidth + 30)
      readonly property real targetHeight: tooltipCol.implicitHeight + 24

      anchors.horizontalCenter: parent.horizontalCenter
      y: mediaPill.hovered ? 13 : -13
      width: mediaPill.hovered ? targetWidth : Math.min(mediaPill.width * 0.7, targetWidth)
      height: mediaPill.hovered ? targetHeight : 14
      radius: mediaPill.hovered ? 12 : 100
      opacity: mediaPill.hovered ? 1 : 0
      scale: mediaPill.hovered ? 1.0 : 0.75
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
        opacity: mediaPill.hovered ? 1 : 0

        Behavior on opacity { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }

        // Header: Player App & State
        RowLayout {
          Layout.fillWidth: true
          spacing: 12

          Text {
            Layout.fillWidth: true
            font { family: "SF Compact Display"; weight: 600; pixelSize: 13 }
            color: "#99e4e4e4"
            text: mediaPill.playerName
          }

          Text {
            font { family: "SF Compact Display"; weight: 600; pixelSize: 12 }
            color: "#99e4e4e4"
            text: mediaPill.isPlaying ? "Playing" : "Paused"
          }
        }

        // Divider
        Rectangle {
          Layout.fillWidth: true
          height: 1
          color: "#1affffff"
        }

        // Track Title
        Text {
          Layout.fillWidth: true
          maximumLineCount: 1
          elide: Text.ElideRight
          font { family: "SF Compact Display"; weight: 600; pixelSize: 14 }
          color: "#e4e4e4"
          text: mediaPill.trackTitle
        }

        // Artist / Album
        Text {
          visible: mediaPill.trackArtist !== ""
          Layout.fillWidth: true
          maximumLineCount: 1
          elide: Text.ElideRight
          font { family: "SF Compact Display"; weight: 600; pixelSize: 12 }
          color: "#99e4e4e4"
          text: mediaPill.trackAlbum !== ""
                ? (mediaPill.trackArtist + " — " + mediaPill.trackAlbum)
                : mediaPill.trackArtist
        }

        // Playback Controls Row
        RowLayout {
          Layout.fillWidth: true
          Layout.topMargin: 2
          spacing: 8

          // Previous Button
          Rectangle {
            Layout.fillWidth: true
            height: 28
            radius: 100
            color: prevMouse.containsMouse ? "#26ffffff" : "#14ffffff"
            border.width: 1
            border.color: "#26ffffff"

            Text {
              anchors.centerIn: parent
              font { family: "JetBrainsMono Nerd Font Propo"; weight: 600; pixelSize: 13 }
              color: "#e4e4e4"
              text: "󰒮"
            }

            MouseArea {
              id: prevMouse
              anchors.fill: parent
              hoverEnabled: true
              cursorShape: Qt.PointingHandCursor
              onClicked: mediaPill.activePlayer?.previous()
            }
          }

          // Play / Pause Button
          Rectangle {
            Layout.fillWidth: true
            height: 28
            radius: 100
            color: playMouse.containsMouse ? "#e4e4e4" : "#26ffffff"
            border.width: 1
            border.color: "#4dffffff"

            Text {
              anchors.centerIn: parent
              font { family: "JetBrainsMono Nerd Font Propo"; weight: 600; pixelSize: 13 }
              color: playMouse.containsMouse ? "#121212" : "#e4e4e4"
              text: mediaPill.isPlaying ? "󰏤" : "󰐊"
            }

            MouseArea {
              id: playMouse
              anchors.fill: parent
              hoverEnabled: true
              cursorShape: Qt.PointingHandCursor
              onClicked: mediaPill.activePlayer?.togglePlaying()
            }
          }

          // Next Button
          Rectangle {
            Layout.fillWidth: true
            height: 28
            radius: 100
            color: nextMouse.containsMouse ? "#26ffffff" : "#14ffffff"
            border.width: 1
            border.color: "#26ffffff"

            Text {
              anchors.centerIn: parent
              font { family: "JetBrainsMono Nerd Font Propo"; weight: 600; pixelSize: 13 }
              color: "#e4e4e4"
              text: "󰒭"
            }

            MouseArea {
              id: nextMouse
              anchors.fill: parent
              hoverEnabled: true
              cursorShape: Qt.PointingHandCursor
              onClicked: mediaPill.activePlayer?.next()
            }
          }
        }
      }
    }
  }
}