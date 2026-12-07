import QtQuick
import Quickshell
import Quickshell.Wayland
import "services"

// Caelestia's volume/brightness OSD on every screen, as Caelestia shows it. Osd.qml hands it
// Omarchy's volume and brightness `osd show` calls; it also shows on any change of the default
// sink's volume or mute, as Caelestia's does.
Scope {
  id: root

  function show(): void {
    for (const w of windows.instances) w.panel.show()
  }

  function showBrightness(value: real): void {
    Brightness.report(value)
    show()
  }

  // PipeWire reports the sink's values once it binds at start; that is not a change.
  property bool armed: false
  Timer { running: true; interval: 1500; onTriggered: root.armed = true }

  Connections {
    target: Audio
    function onVolumeChanged() { if (root.armed) root.show() }
    function onMutedChanged() { if (root.armed) root.show() }
  }

  Variants {
    id: windows
    model: Quickshell.screens

    PanelWindow {
      id: win

      required property var modelData
      readonly property alias panel: panel

      screen: modelData
      // Mapped only while the card is out or sliding.
      visible: panel.shown || panel.offsetScale < 1
      color: "transparent"
      anchors { top: true; bottom: true; right: true }
      implicitWidth: Math.max(1, panel.card.width + 5)
      exclusionMode: ExclusionMode.Ignore
      WlrLayershell.namespace: "caelestia-osd"
      WlrLayershell.layer: WlrLayer.Overlay
      WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
      // Only the card takes the mouse; the rest of the strip clicks through.
      mask: Region { item: panel.region }

      HoverHandler { parent: win.contentItem; onHoveredChanged: panel.hovered = hovered }

      OsdPanel { id: panel; anchors.fill: parent }
    }
  }
}
