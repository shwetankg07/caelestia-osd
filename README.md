# Caelestia OSD

Caelestia's volume and brightness slide-out, in place of Omarchy's on-screen display.

When you change the volume or brightness, a panel slides in from the right edge of the
screen with both sliders. You can drag them too. The volume slider goes past 100% (up to
150%); above 100% the fill and handle turn amber so you can see the boost.

It is a clone of `omarchy.osd`, so Omarchy's volume and brightness keys send their
updates here with no extra setup. Other OSD messages (keyboard light, mic, media,
touchpad, power) still use Omarchy's own display.

Tested on Omarchy 4.5.0.

## Install

```bash
omarchy plugin add https://github.com/shwetankg07/caelestia-osd --enable
```

Only one clone of `omarchy.osd` can be in use at a time. Disable any other OSD plugin first.

## Remove

```bash
omarchy plugin remove shwetankg07.caelestia-osd
```

Omarchy's own on-screen display comes back.

## Credits and license

- Panel, sliders and components from [caelestia-dots/shell](https://github.com/caelestia-dots/shell)
  (commit `1e44367`), GPL-3.0.
- On-screen display service from [Omarchy](https://github.com/basecamp/omarchy), MIT,
  see `LICENSE.omarchy`.
- Google Sans Flex is under the SIL Open Font License (`assets/google-sans-flex/LICENSE`).

The plugin as a whole is GPL-3.0 (`LICENSE`).
