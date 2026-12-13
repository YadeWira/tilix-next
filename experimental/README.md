# experimental

Everything here is inherited from upstream Tilix and is not maintained by
tilix-next. It is kept because it is part of the fork's history, not because
it is expected to work.

* `flatpak/`: a Flatpak manifest pinned to the GNOME 3.34 runtime, which
  current `flatpak-builder` versions can no longer build
  (upstream issue [gnunn1/tilix#2146](https://github.com/gnunn1/tilix/issues/2146)).
* `vte/`: patches against VTE 0.44 to 0.54 for the alternate-screen event and
  for disabling VTE's background draw. The alternate-screen patch is no longer
  needed for triggers to fire on stock VTE.

Nothing in this directory is needed to build or run tilix-next.
