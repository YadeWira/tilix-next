# Contributing to tilix-next

## Prerequisites

* A D compiler (LDC is what CI uses; DMD also works) and `dub`.
* GTK 3, VTE (`vte-2.91`), libsecret, X11 and zlib development packages.
  `.github/workflows/build-test.yml` lists the Debian/Ubuntu names.
* For a Meson build: `meson`, `ninja` and the `gtkd-3` and `vted-3` libraries.

## Build and test

```
dub build --compiler=ldc2
dub test  --compiler=ldc2
```

CI also builds with Meson, so a new source file must be listed in
`meson.build` as well:

```
meson setup builddir && ninja -C builddir && meson test -C builddir
```

Running the binary needs the compiled settings schema and resource bundle of
the same revision. Install them with `sudo ./scripts/install.sh`; an older
installed schema makes a newer binary abort on the keys it does not know.

## Code layout

| Path | Contents |
|---|---|
| `source/gx/tilix/` | The application: windows, sessions, sidebar, preferences |
| `source/gx/tilix/terminal/` | The terminal widget and what belongs to it |
| `source/gx/gtk/`, `source/gx/util/` | Helpers that do not depend on the application |
| `source/secret*`, `source/x11/` | Hand-written bindings |
| `data/` | Settings schema, UI files, CSS, desktop integration |
| `po/` | Translations, regenerated with `scripts/extract-strings.sh` |

A new setting needs a key in `data/gsettings/`, a constant in
`preferences.d` and, usually, a control in `prefeditor/`. A new shortcut also
needs an entry in `data/resources/ui/shortcuts.ui`.

## Releases

See [RELEASE.md](RELEASE.md). Upstream syncing is described in
[docs/upstream.md](docs/upstream.md).
