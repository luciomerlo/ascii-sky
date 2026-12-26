# ASCII Sky for Omarchy

An animated ASCII sky as your [Omarchy](https://omarchy.org) wallpaper. Right-click it to pick
**Day**, **Sunset**, **Night** or **Auto**, and the bar and its panels change colour with it.

> **Based on [unvalley/ascii-sky](https://github.com/unvalley/ascii-sky)** by
> [unvalley](https://github.com/unvalley). This is a fork: the sky itself, its artwork and its
> engine are unvalley's work, used under the [MIT License](LICENSE). The fork adds the Omarchy
> plugin around it. It is not affiliated with or endorsed by unvalley or Omarchy.

## Install

```bash
omarchy pkg add webkitgtk-6.0 gtk4-layer-shell python-gobject
omarchy plugin add https://github.com/luciomerlo/ascii-sky.git --enable
omarchy bar background opaque   # so the bar shows its colour
```

Turn it off with `omarchy plugin disable luciomerlo.ascii-sky`, or uninstall it with
`omarchy plugin remove luciomerlo.ascii-sky`, or pick **Uninstall** in the right-click menu,
which asks first. Your own bar colours come back; the opaque bar stays until you run
`omarchy bar background none`.

After updating the plugin, run `omarchy restart shell`: the shell keeps the old code until then.

## What it does

- **Right-click the desktop** for the menu. The choice is remembered.
- **Auto** follows the sun over your time zone's city, worked out offline: Day from sunrise,
  Sunset from about an hour before the sun sets until nightfall, then Night.
- **The whole shell** takes the sky's colours: bar, panels, menus, notifications, tooltips and
  dialogs. They are set in `~/.config/omarchy/shell.toml`, where other settings are left alone.
- **It rests** while windows cover the desktop, the screen is locked or off.
- **Every Omarchy language**: the menu follows Setup > Region > Language. To fix a translation,
  edit its file in [`i18n/`](i18n).

From a script: `gapplication action io.github.luciomerlo.AsciiSky theme "'auto'"`
(`light`, `sunset`, `dark` or `auto`).

The sky covers Omarchy's own background, so double-clicking the desktop no longer opens the
background and theme pickers. Both are still in the Omarchy menu.

## Changes from the original

- `src/`: a `scale` option and `setPaused()`.
- `wallpaper/`: the page and the program that puts it on the desktop. Rebuild the page's
  `bundle.js` with `pnpm build:wallpaper`; test the program with
  `python3 -B wallpaper/test_wallpaper.py`.
- `manifest.json`, `Service.qml`, `i18n/`: the Omarchy plugin.

---

# The original README

## ascii-sky

A painted blue sky in ASCII on a canvas.
It is the sky at the top of [my website](https://unvalley.me).

https://github.com/user-attachments/assets/b6954efa-1118-4c32-b5b6-e8f6eaaf9829

Day, Sunset (Vice City Inspired) and Night.

### Run it:

```bash
pnpm install
pnpm dev
```

```ts
const sky = mountSky(canvas, { theme: "auto" }); // "light", "sunset", "dark" or "auto"
```

For React there is `<AsciiSky />` in `src/react.tsx`. To make a sky from
your own picture, see [scripts/README.md](scripts/README.md).

### Acknowledgements:

this work inspired by

- Dao's koi fish: https://www.daoho.dev/
- stacked's shark: https://github.com/stackedlol/ascii-sharks
- Alex Harri's [ASCII rendering](https://alexharri.com/blog/ascii-rendering), which the cloud edges are drawn after
