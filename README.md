![Build Status](https://github.com/YadeWira/tilix-next/actions/workflows/build-test.yml/badge.svg)
# Tilix-Next
A tiling terminal emulator for Linux using GTK+ 3. The upstream Tilix web site for users is available at [https://gnunn1.github.io/tilix-web](https://gnunn1.github.io/tilix-web).

> **tilix-next** is an actively maintained fork of [gnunn1/tilix](https://github.com/gnunn1/tilix), picking up bug fixes and small features from that
> project's open issues and pull requests while it looks for new maintainers.
>
> * **Issues:** open them in [this repository](https://github.com/YadeWira/tilix-next/issues).
> * **Scope:** GTK 3 only. The GTK 4 port is deferred; the `gtk4-port` branch is kept for reference and is not maintained.
> * **Experimental:** [Sixel image support](#images-sixel) is provided as-is and is not maintained.
> * **Install name:** Tilix-Next installs as `tilix-next` with desktop ID `com.gexperts.TilixNext`, own settings under `/com/gexperts/TilixNext/` and own data directory `share/tilix-next`, so it can coexist with Tilix without overwriting it. Builds made before the rename used the name `tilix-ng`; their settings do not carry over, and they should be uninstalled with their own `scripts/uninstall.sh`.

###### Screenshot
![Screenshot](https://gnunn1.github.io/tilix-web/assets/images/gallery/tilix-screenshot-1.png)

### About

Tilix-Next is a tiling terminal emulator which uses the VTE GTK+ 3 widget with the following features:

* Layout terminals in any fashion by splitting them horizontally or vertically
* Terminals can be re-arranged using drag and drop both within and between windows
* Terminals can be detached into a new window via drag and drop
* Tabs or sidebar list current sessions
* Input can be synchronized between terminals so commands typed in one terminal are replicated to the others
* The grouping of terminals can be saved and loaded from disk
* Terminals support custom titles
* Color schemes are stored in files and custom color schemes can be created by simply creating a new file
* Transparent background
* Background images
* [Quake mode](https://github.com/gnunn1/tilix/wiki/Quake-Mode) (upstream wiki) support (i.e. drop-down terminal)
* Custom hyperlinks
* Automatic (triggered) profile switches based on hostname and directory
* Supports notifications when processes are completed out of view. Requires the Fedora notification patches for VTE
* Trigger support: match regexes against terminal output to update titles/badges, send text, run commands, show
  notifications, or (tilix-next) prompt to copy matched text to the clipboard — a safe alternative to OSC 52, since
  it requires both a trigger you configured yourself and an explicit click, see the [upstream wiki](https://github.com/gnunn1/tilix/wiki/Automatic-(Triggered)-Profile-Switching).
  The [tilix-next wiki](https://github.com/YadeWira/tilix-next/wiki/Features#clipboardprompt-trigger) shows how to set it up.
* Experimental badge support (Requires patched VTE, see the [upstream wiki](https://github.com/gnunn1/tilix/wiki/Badges))
* (tilix-next, experimental) Optional Sixel image protocol support, so programs can draw real images directly in the terminal — see [Images (Sixel)](#images-sixel) for the VTE requirements

The application was written using GTK 3 and an effort was made to conform to GNOME Human Interface Guidelines (HIG). As a result, it does use CSD (i.e. the GTK HeaderBar)
though it can be disabled if necessary.

### What tilix-next adds

How to find and use each of these is described in [Features](https://github.com/YadeWira/tilix-next/wiki/Features).

* Two shortcuts per action; `Ctrl+Tab` can be captured
* Per-profile background image and output logging
* Move the active terminal to another session, rotate the layout, filter the session sidebar by typing
* Resize the quake window by dragging its edge
* Options for right-click paste, stripping trailing whitespace on copy, notification on bell, confirmation when closing a session with several terminals, new session placement and padding around the terminal
* Tooltip with the target of OSC 8 hyperlinks, `${sessionNumber}` in the session name, scroll to beginning/end actions, `--role` option
* `ClipboardPrompt` trigger action, `Ctrl+Backspace` remapping, a "Clear" action, a "Scale (fit)" background mode and the GitHub Dark color scheme
* Experimental Sixel support (needs a patched VTE)

[NEWS](NEWS) also lists the bug fixes.

### Dependencies

To run, Tilix-Next needs:
* GTK 3
* VTE (GTK 3 build, `vte-2.91`) 0.46 or later
* GSettings and dconf
* X11 and zlib libraries
* libsecret (password manager)
* [Nautilus-Python](https://wiki.gnome.org/Projects/NautilusPython) (only for Nautilus integration)

Build requirements are listed under [Building](#building).

### Migrating Settings From Tilix

Tilix-Next does not copy settings from Tilix. To copy them yourself:

```
dconf dump /com/gexperts/Tilix/ | dconf load /com/gexperts/TilixNext/
```

Bookmarks and custom color schemes are files; copy them with:

```
mkdir -p ~/.config/tilix-next
cp -r ~/.config/tilix/. ~/.config/tilix-next/
```

Both commands overwrite values or files of the same name in Tilix-Next and leave Tilix unchanged.

### Optional Fonts
In some of the screenshots, the `powerline` statusline shell plugin is used. In order to ensure it works well, you may need to install its [fonts](https://github.com/powerline/fonts)
and ensure Tilix-Next is aware of them. They can be installed via `sudo apt install fonts-powerline` on Debian/Ubuntu and `sudo dnf install powerline-fonts` on Fedora/RedHat-based
Linux distributions.
After installing the fonts, select the "Powerline Symbols" font in Tilix-Next via **Preferences -> Default -> Custom Font**. Sessions are updated automatically.

### Images (Sixel)

**Status: experimental.** This needs a patched, development-snapshot VTE that no distribution ships, so treat it as a preview rather than a supported feature.

Tilix can display real images inline via the Sixel protocol (`img2sixel foo.png`, `chafa -f sixel foo.png`, and anything else
that emits sixel). Turn it on per profile under **Preferences → Profile → Compatibility → "Enable Sixel image support"**; it is
off by default, matching VTE's own default.

**This needs a VTE that can actually draw images, which no distro currently ships.** Two separate upstream gaps are in the way:

1. **No stable VTE release contains sixel at all.** Upstream carries the sixel sources in `master` and strips them again right
   before every release, restoring them afterwards — so 0.76.x through 0.84.1 all ship without a single sixel file, without the
   `sixel` meson option, and without `image.cc`. On those builds `vte_terminal_set_enable_sixel()` exists as an API symbol but is
   a silent no-op. (`sixel` is additionally a build option defaulting to `false`, so even the development snapshots that do carry
   the code have it compiled out unless asked for.)
2. Even with `-Dsixel=true`, VTE decodes sixel images and stores them, but **never draws them**: the cursor advances past a
   correctly-sized blank gap where the picture should be. `patches/vte-draw-sixel-images.patch` in this repository fixes that in
   43 lines by calling VTE's own already-written `Image::paint()` from the drawing code.

The Tilix side works as soon as it is given such a VTE; nothing else is needed here.

#### Option 1: build it with the provided script (recommended)

```
./scripts/build-vte-sixel.sh
```

Clones VTE at a pinned commit, applies the patch, and installs to `~/.local/vte-sixel` (pass a different prefix as the first
argument). Your system VTE is not touched. Then:

```
LD_LIBRARY_PATH="$HOME/.local/vte-sixel/lib/x86_64-linux-gnu" tilix-next
```

#### Option 2: build it by hand

If you would rather drive it yourself, or need to adapt it to a distro other than Debian/Ubuntu, the equivalent manual steps —
dependencies, the GCC 14 requirement, meson flags, and how to verify the result — are written out in
[patches/README.md](patches/README.md).

To make it permanent, set `LD_LIBRARY_PATH` in your `.desktop` launcher or a shell wrapper. To undo everything, delete the prefix
directory; nothing outside it was modified.

#### A word on stability

Since sixel exists only in VTE's development branch, this necessarily builds a development snapshot rather than a release — the
build even prints *"This is an unstable development release!"*. Two things keep that contained: the script pins one specific
commit, so the result is reproducible instead of whatever `master` happens to be today, and the library is installed into a
private prefix that only the Tilix you launch with `LD_LIBRARY_PATH` will load. Your system VTE, and therefore every other
terminal on the machine, is untouched. If Tilix starts behaving oddly after this, suspect the VTE swap first and just drop the
`LD_LIBRARY_PATH` to get back to the distro library.

### Support

If you are having issues with tilix-next, see [Troubleshooting](https://github.com/YadeWira/tilix-next/wiki/Troubleshooting) and open an issue in [this repository](https://github.com/YadeWira/tilix-next/issues). If the problem also affects upstream Tilix, say so in the report: the fix may belong upstream.

### Localization

21 languages have every string translated. The translations were inherited from upstream Tilix; strings added by tilix-next are machine translated and have not been reviewed by native speakers. Man page translations were not updated. See [Translations](https://github.com/YadeWira/tilix-next/wiki/Translations).

tilix-next handles translations in this repository and has no Weblate project: send changes to the `.po` files as pull requests here. `scripts/extract-strings.sh` regenerates `po/tilix-next.pot` and merges new strings into every `.po` file; the release script runs it.

### Building

Tilix-Next is written in [D](https://dlang.org/) with GTK 3 through the gtkd bindings. There are no published releases or distribution packages: install it from source. See also [Installation](https://github.com/YadeWira/tilix-next/wiki/Installation) and [CONTRIBUTING.md](CONTRIBUTING.md).

#### Build Dependencies

* A D compiler (LDC or DMD) and `dub`. `dub` downloads the D dependency, [gtkd](http://gtkd.org/) 3.11.0.
* Development packages for GTK 3, VTE, libsecret, X11 and zlib. The Debian/Ubuntu package names used by CI are in [.github/workflows/build-test.yml](.github/workflows/build-test.yml).
* For `scripts/install.sh`: `install`, `glib-compile-schemas`, `glib-compile-resources`, `msgfmt`, `desktop-file-validate`, `gtk-update-icon-cache`, and `xdg-desktop-menu` when installing to `/usr` or `/usr/local`. On Ubuntu, `glib-compile-resources` is in `libgio-2.0-dev-bin`.
* Optional: `po4a-translate`, to install the translated man pages.

Build from the repository root:

```
dub build --build=release
```

A Meson build is also supported; see [CONTRIBUTING.md](CONTRIBUTING.md) and the [upstream wiki page on Meson](https://github.com/gnunn1/tilix/wiki/Building-with-Meson).

### Install Tilix-Next

After building, run one of:

```
sudo ./scripts/install.sh              # installs to /usr
sudo ./scripts/install.sh /usr/local   # stays outside what apt manages
```

The installed command is `tilix-next`. Tilix and Tilix-Next keep separate settings, desktop files, icons, D-Bus names and data directories.

Any other prefix works too (for example `./scripts/install.sh $HOME/.local`, without `sudo`), but `PREFIX/share` must then be in your `XDG_DATA_DIRS`.

The [packages listed upstream](https://gnunn1.github.io/tilix-web/#packages) build upstream Tilix and do not contain this fork's changes.

#### Uninstall Tilix-Next

From the checkout, pass the same prefix used to install (none means `/usr`):

```
sudo ./scripts/uninstall.sh
sudo ./scripts/uninstall.sh /usr/local
```

Your settings and the files in `~/.config/tilix-next` are kept.
