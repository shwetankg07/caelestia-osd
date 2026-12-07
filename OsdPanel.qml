pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Shapes
import "config"
import "components"
import "services"
import "modules/osd" as Osd

// Caelestia's OSD (modules/osd/Wrapper.qml) drawn against the right screen edge: the card slides
// out of the edge, and two concave corners join it to the edge, as Caelestia's border does.
// Shows on show(), hides Config.osd.hideDelay later unless hovered.
Item {
  id: root

  property bool shown: false
  property bool hovered: false
  property real offsetScale: shown ? 0 : 1
  readonly property real radius: Tokens.rounding.extraLarge
  readonly property alias card: card
  readonly property alias region: region
  readonly property alias content: content
  // How much of the card is out of the edge right now.
  readonly property real shownWidth: Math.max(0, root.width - card.x)

  function show(): void {
    shown = true
    timer.restart()
  }

  onHoveredChanged: if (!hovered && shown) timer.restart()

  Behavior on offsetScale {
    Anim {}
  }

  Timer {
    id: timer
    interval: Config.osd.hideDelay
    onTriggered: if (!root.hovered) root.shown = false
  }

  // The drawn area, for the window's input mask: empty while hidden.
  Item {
    id: region
    x: root.width - root.shownWidth
    y: card.y - root.radius
    width: card.visible ? root.shownWidth : 0
    height: card.height + 2 * root.radius
  }

  Item {
    anchors.fill: region
    clip: true
    visible: card.visible

    Corner { x: parent.width - width; y: 0 }
    Corner { x: parent.width - width; y: parent.height - height; flip: true }
  }

  Rectangle {
    id: card

    visible: root.offsetScale < 1
    x: root.width - width + (width + 5) * root.offsetScale
    anchors.verticalCenter: parent.verticalCenter
    width: content.implicitWidth
    height: content.implicitHeight
    color: Colours.palette.m3surface
    topLeftRadius: root.radius
    bottomLeftRadius: root.radius
    opacity: 1 - root.offsetScale

    Osd.Content {
      id: content

      anchors.fill: parent
      monitor: Brightness.monitor
      screenState: state
      volume: Audio.volume
      muted: Audio.muted
      sourceVolume: Audio.sourceVolume
      sourceMuted: Audio.sourceMuted
      brightness: Brightness.monitor.brightness
    }
  }

  ScreenState { id: state; modelData: null }

  // A concave fillet: fills its square except a quarter circle centred on the corner away from
  // the edge and the card, so the card's straight edge curves into the screen edge.
  component Corner: Shape {
    property bool flip: false
    width: root.radius
    height: root.radius
    preferredRendererType: Shape.CurveRenderer
    transform: Scale { origin.y: root.radius / 2; yScale: flip ? -1 : 1 }

    ShapePath {
      fillColor: Colours.palette.m3surface
      strokeWidth: -1
      startX: root.radius
      startY: 0
      PathLine { x: root.radius; y: root.radius }
      PathLine { x: 0; y: root.radius }
      PathArc { x: root.radius; y: 0; radiusX: root.radius; radiusY: root.radius; direction: PathArc.Counterclockwise }
    }
  }
}
