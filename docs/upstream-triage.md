# Upstream triage: gnunn1/tilix

Date: 2026-12-13. Scope: the 446 open issues and 13 open pull requests of
`gnunn1/tilix`, read in full and checked against this fork's `master`
(GTK 3, D, gtk-d). Line numbers are from `master` at `6a2d10af` and move as
the code changes.

This document keeps the conclusions. The raw issue bodies and comments were
fetched with `gh` and are not stored here; see "Re-fetching" at the end.

## Already done in tilix-next

* Ports of upstream pull requests: #2023, #2143, #2204, #2215, #2219, #2231,
  #2232, #2293, #2298, #2302.
* Fixes for upstream issues: #1237, #1825, #2012, #2149, #2178, #2210, #2244,
  #2245, #2301, and the build half of #2239.
* #2198 (OSC 52) is answered with the ClipboardPrompt trigger action instead.
* Triggers work on stock VTE, so the VTE patches for them are not needed.

## Open pull requests

| # | What | Verdict |
|---|---|---|
| 2298 | False "VTE Configuration Issue" warning on early keypress | ported |
| 2302 | Edit the terminal title from the title popover | ported |
| 2303 | openSUSE instruction for powerline fonts in the README | not taken: the package name `powerline-fonts` could not be confirmed |
| 1728 | `&` on function references for `HashTable` | obsolete with gtk-d 3.11 |
| 2282 | Migration from gtk-d to GID | out of scope (GTK 4) |

## Small fixes

Each was checked against `master`; "Where" is where the defect is.

| # | What | Where | Evidence |
|---|---|---|---|
| 1691, 1776 | Tabs are too wide: the title `GtkStack` is homogeneous | `appwindow.d:2143` | `setHhomogeneous(false)`, tested by three users, last 2025-05 |
| 1920 | Quake height slider stops at 90, the schema allows 100 | `prefdialog.d:1360` | two users; workaround is `gsettings` |
| 1270 | "Show File Browser" passes null to `filenameToUri` without OSC 7 | `terminal.d:764` | three reporters, 2018-2019 |
| 1709 | Title is not refreshed after a profile switch | `terminal.d:2771` | the title key is missing from `applyPreferences()` |
| 2077, 2175 | Export button is disabled when reopening a Custom scheme | `profileeditor.d:533, 863` | traced with line numbers in 2024 |
| 2257 | Proxy environment is malformed: `http://http://host`, misplaced `@` | `terminal.d:3389` | reporter 2025-03 |
| 2059, 1759 | OSC 10/11 background is ignored: `COMPILE_VTE_BACKGROUND_COLOR = false` | `constants.d:45` | filed by the VTE maintainer; needs a visual check of transparency |
| 1746 | With a maximized terminal, Ctrl+Shift+D reaches VTE as `^D` and closes the shell | `appwindow.d:1044` | 2019, confirmed 2024 |
| 2290 | A maximized terminal dragged to another window stays maximized | `terminal.d:3594`, `session.d:725` | 2026-05 |
| 2287 | Rapid Ctrl+Shift+T loses the working directory | `appwindow.d:783, 1956` | forwarded from ptyxis#570 by a VTE developer |
| 2182 | "Restart the command" grabs focus on every restart | `terminal.d:2056, 3079` | 2023-08 |
| 2234 | Focus-follows-mouse gives focus back to the old terminal when splitting | `terminal.d:1192` | contributor report, 2024-08 |
| 1934 | Ctrl+C is sent on key release and gets lost when typing fast | `terminal.d:1202` | exact reproduction, 2020-08 |
| 1951 | "On new instance" is ignored when launched from the launcher | `application.d:460` | D-Bus activation path, 2020-10 |
| 2153 | `${username}` is always empty: `updateUsername()` is never called | `terminal.d:4864` | 2023-02 |
| 1841 | Flatpak: forced `GC.collect()` inside a D-Bus callback, plus a debug warning | `terminal.d:3257` | crashes reported 2020-2025 |

## Medium, or needs investigation

| # | What | Evidence |
|---|---|---|
| 2080 | The password manager does not save | four reporters 2022-2024; the libsecret store works, the reload fails |
| 2246 | The selection is dropped when drag-select autoscrolls | six reporters 2024-2026; gnome-terminal is unaffected |
| 1892 | Unfocused dim ignores truecolor and OSC 4 | VTE maintainer, 2020; the dim swaps the palette (`vte.setColors`, `terminal.d:2502`) |
| 1777 | The PTY is created at 24x80 and resized afterwards | four-line patch from the VTE maintainer; visible as zsh's `%` (#1751) |
| 2123 | Alt+arrows do nothing with a maximized terminal | diagnosed 2025-10 |
| 2134 | Extra instances do not inherit the environment | 2024-09 |
| 1845 | Two sessions loaded from the same file share a UUID | diagnosed by the reporter, 2020 |
| 1909 | Quake at the bottom ignores the monitor's vertical offset | `appwindow.d:1414` |
| 2154, 2192 | The `-e`/`-x` rewriting in `app.d` is fragile; `-x` is missing from `--help` | 2023 |
| 2205, 2044 | Tilix exits when the icon theme has a broken SVG | 2024 |
| 2276 | `prompt-on-close` exists in the schema but not in the UI | 2025-10 |
| 2250 | Wayland with GTK 3.24.43 ignores the profile size | 2025-01; needs a Wayland session |
| 2261 | "Save → Open" restores only two terminals | no session file attached |
| 2265 | The strip behind the tabs does not follow the dark theme | 2025-06, 2026-04 |
| 2183 | LDC link flag in `dub.json` | 2023-08 |
| 2191 | `po4a-translate` is deprecated in `data/man/meson.build` | 2023-11 |
| 2146, 1686 | The Flatpak manifest is on the GNOME 3.34 runtime | working recipe posted 2025-01 |
| 2169 | Flatpak crash: malformed GVariant in `buildHostCommandVariant()` | upstream commit `2318e3df`, never merged |
| 1304 | Flatpak login shell is broken | 2018, confirmed 2026-02 |
| 1787 | `-a app-new-session` does not inherit the profile | 2019 |
| 1932 | Focus is not restored after the password dialog | 2020 |
| 1913 | Ctrl+Tab cannot be bound | GTK 3 limitation, five comments |
| 1954, 1875 | An OSC 7 hostname mismatch triggers the VTE warning and `$HOME` | 2020-2022 |
| 1797 | Kinetic scrolling: `enable-fallback-scrolling` | tested with GTK Inspector, 2024 |
| 2159 | Touchscreen scroll: `set_scroll_unit_is_pixels` (VTE 0.66 or newer) | 2023 |
| 1618 | The quake window hides when Preferences opens | 2019 |
| 1863 | A custom link command is not saved | 2020, unconfirmed |

## Contained features

| # | What |
|---|---|
| 631 | Two shortcuts per action (the design was approved upstream in 2017) |
| 2274 | Background image per profile |
| 2136 | Position of the new tab: append or insert |
| 2119 | Paste with right-click |
| 2024 | Padding around the terminal |
| 1952 | `${sessionNumber}` in the tab title |
| 2156 | Tooltip for links |
| 2161 | Strip trailing spaces on copy |
| 1582 | Confirm closing a tab with several terminals |
| 2299 | Resize the quake window by dragging |
| 887 | Rotate the layout |
| 1139 | Automatic session logging |
| 1080 | Move a terminal to another session |
| 2055 | Type-to-filter in the session sidebar |
| 1788 | `--role` option |
| 1844 | Actions to scroll to the beginning and the end |
| 1219 | Desktop notification on bell |

## Not worth doing

About 60% of the open issues:

* support questions and "how do I" reports;
* bugs in VTE, GTK, Pango or readline that Tilix cannot fix: #2047, #2259,
  #2262, #2254, #1601 and others;
* theme and icon problems: #2227, #2243, #2237;
* Windows, mobile and GTK 4 requests: #2233, #2184, #2013;
* large redesigns.

## Re-fetching

```
gh issue list -R gnunn1/tilix --state open --limit 1000 \
  --json number,title,labels,createdAt,updatedAt,comments,author,url
gh pr list -R gnunn1/tilix --state open --limit 100 \
  --json number,title,createdAt,updatedAt,author,url,additions,deletions,changedFiles
gh issue view <number> -R gnunn1/tilix --json number,title,body,comments
```
