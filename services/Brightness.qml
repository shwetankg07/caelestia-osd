pragma Singleton

import QtQuick
import Quickshell

// Stand-in for Caelestia's Brightness service on this laptop. Caelestia probes external
// monitors with ddcutil and writes backlights with brightnessctl; here both would touch the
// NVIDIA dGPU (its ports, and its nvidia_0 backlight). Omarchy's own script already picks the
// right display, so values come from Omarchy's `osd show` and changes go back through it.
Singleton {
  id: root

  readonly property QtObject monitor: QtObject {
    // 0..1, like Caelestia's Brightness.Monitor.brightness.
    property real brightness: 0
    signal changed()

    // Drags fire many moves; the script runs at most every 50 ms, with the last value.
    function setBrightness(value: real): void {
      brightness = Math.max(0, Math.min(1, value))
      throttle.pending = brightness
      if (!throttle.running) throttle.start()
    }
  }

  function getMonitorForScreen(screen): QtObject {
    return monitor
  }

  // From Omarchy's osd IPC: the brightness its script just set.
  function report(value: real): void {
    monitor.brightness = Math.max(0, Math.min(1, value))
    monitor.changed()
  }

  property Timer throttle: Timer {
    property real pending: -1
    interval: 50
    onTriggered: {
      if (pending < 0) return
      Quickshell.execDetached(["omarchy-brightness-display", "--no-osd", Math.round(pending * 100) + "%"])
      pending = -1
    }
  }
}
