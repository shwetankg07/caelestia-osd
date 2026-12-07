.pragma library

// Which of Omarchy's `osd show` calls Caelestia's OSD takes over: volume and brightness levels.
// Everything else (keyboard light, mic, media, touchpad, power, plain messages) keeps the card.
function kindFor(iconKey, hasProgress) {
  var k = String(iconKey || "")
  if (!hasProgress) return ""
  if (k === "brightness") return "brightness"
  if (k === "volume" || k.indexOf("volume-") === 0 || k === "mute" || k === "muted") return "volume"
  return ""
}
