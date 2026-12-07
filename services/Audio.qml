pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import "../config"

// Port: the default sink/source part of Caelestia's Audio service, which its OSD reads and sets.
// Device switching, streams, cava and toasts are left out; Omarchy has its own.
Singleton {
  id: root

  readonly property PwNode sink: Pipewire.defaultAudioSink
  readonly property PwNode source: Pipewire.defaultAudioSource

  readonly property bool muted: !!sink?.audio?.muted
  readonly property real volume: sink?.audio?.volume ?? 0

  readonly property bool sourceMuted: !!source?.audio?.muted
  readonly property real sourceVolume: source?.audio?.volume ?? 0

  function setVolume(newVolume: real): void {
    if (sink?.ready && sink?.audio) {
      sink.audio.muted = false
      sink.audio.volume = Math.max(0, Math.min(GlobalConfig.services.maxVolume, newVolume))
    }
  }

  function incrementVolume(amount: real): void {
    setVolume(volume + (amount || GlobalConfig.services.audioIncrement))
  }

  function decrementVolume(amount: real): void {
    setVolume(volume - (amount || GlobalConfig.services.audioIncrement))
  }

  function setSourceVolume(newVolume: real): void {
    if (source?.ready && source?.audio) {
      source.audio.muted = false
      source.audio.volume = Math.max(0, Math.min(GlobalConfig.services.maxVolume, newVolume))
    }
  }

  function incrementSourceVolume(amount: real): void {
    setSourceVolume(sourceVolume + (amount || GlobalConfig.services.audioIncrement))
  }

  function decrementSourceVolume(amount: real): void {
    setSourceVolume(sourceVolume - (amount || GlobalConfig.services.audioIncrement))
  }

  PwObjectTracker {
    objects: [root.sink, root.source].filter(n => n)
  }
}
