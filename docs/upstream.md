# Relationship with gnunn1/tilix

tilix-next is a permanent fork. It does not send pull requests upstream, and
upstream is in maintenance mode.

## What is picked up

* Fixes and small features from upstream issues and pull requests, ported by
  hand. [upstream-triage.md](upstream-triage.md) records what was read, what
  was taken and what was not.
* Commits that port or answer an upstream item name it as
  `gnunn1/tilix#N`.

## What is not

* The build system, packaging and release process, which this fork owns.
* The installed identity: binary `tilix-next`, app id `com.gexperts.TilixNext`
  and separate settings.
* The GTK 4 work. The notes in [gtk4-port.md](gtk4-port.md) are copied from
  the `gtk4-port` branch for reference.

## How to pick up upstream changes

Read what is new since the last triage, then re-implement or cherry-pick each
change that applies, with tests. Do not merge upstream `master` wholesale:
file names, app id and several subsystems have diverged. Translations are the
one part where importing upstream files may still pay off.
