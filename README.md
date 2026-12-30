# pantheon-extras

An apt repository for elementary OS 8 (noble, amd64), served at
**https://arsfeld.github.io/pantheon-extras**. It carries the latest builds of:

- `pantheon-dock`, from [arsfeld/elementary-dock](https://github.com/arsfeld/elementary-dock)
  (branch `extras`): elementary's dock with folder stacks and zoom. Replaces `io.elementary.dock`.
- `pantheon-paper`, from [arsfeld/pantheon-paper](https://github.com/arsfeld/pantheon-paper):
  PaperWM-style scrolling tiling as a Gala plugin. Moves workspace switching to Ctrl+Super+Left/Right.
- `pantheon-terminal-ghostty`, from [arsfeld/elementary-terminal](https://github.com/arsfeld/elementary-terminal)
  (branch `libghostty-gtk`): elementary Terminal on libghostty. Replaces `io.elementary.terminal`.
- `pantheon-control-center`, from [arsfeld/nixos](https://github.com/arsfeld/nixos/tree/master/packages/wingpanel-indicator-control-center):
  a Control Center in the top bar, after macOS' and GNOME's. Takes the place of elementary's Quick Settings icon.
- `pantheon-power`, from [arsfeld/nixos](https://github.com/arsfeld/nixos/tree/master/modules/desktop/pantheon-power):
  elementary's battery indicator with power use, sensors, the busiest apps and battery health,
  after [Stats](https://github.com/exelban/stats) for macOS. Replaces `wingpanel-indicator-power`.
- `pantheon-stats`, from [arsfeld/nixos](https://github.com/arsfeld/nixos/tree/master/packages/pantheon-stats):
  the processor, memory and network in the top bar, with the widgets you choose in its app, after
  [Stats](https://github.com/exelban/stats) for macOS.
- `pantheon-search`, from [arsfeld/nixos](https://github.com/arsfeld/nixos/tree/master/packages/pantheon-search):
  a launcher with clipboard history, after macOS' Spotlight. Takes the place of elementary's Applications
  menu. A tap of Super opens it, and Super+V the clipboard history.
- `libghostty-gtk-1-0` and `libghostty-gtk-dev`, from [arsfeld/libghostty-gtk](https://github.com/arsfeld/libghostty-gtk):
  the GTK 4 terminal widget Terminal uses.

## Install

```sh
sudo wget -qO /usr/share/keyrings/pantheon-extras.gpg https://arsfeld.github.io/pantheon-extras/pantheon-extras.gpg &&
echo "deb [signed-by=/usr/share/keyrings/pantheon-extras.gpg] https://arsfeld.github.io/pantheon-extras noble main" |
  sudo tee /etc/apt/sources.list.d/pantheon-extras.list &&
sudo apt update
sudo apt install pantheon-dock pantheon-paper pantheon-control-center pantheon-power pantheon-search pantheon-stats pantheon-terminal-ghostty
```

Leave out what you do not want, and log out and back in when it is done. Or let `site/install.sh`
do both: `wget -qO- https://arsfeld.github.io/pantheon-extras/install.sh | sh` asks what to install.

The packages were called `io.elementary.dock-extras`, `io.elementary.terminal-ghostty` and
`wingpanel-indicator-control-center` until 2026-12-30. Those names are now empty packages that
pull in the new ones, so `sudo apt upgrade` moves an existing install over. Terminal is not plain
`pantheon-terminal` because elementary ships a package by that name.

Signing key: `arsfeld apt <alex@rosenfeld.one>`, RSA 4096,
fingerprint `4D10 1C42 0595 DC60 79F4 E577 0D5C 3479 3F4F 06A7`.

## How it works

Each source repo builds its `.deb`s in elementary's OS 8 container and publishes
them as a GitHub Release. `.github/workflows/publish.yml` runs every Monday (to
publish a new build sooner, `gh workflow run publish -R arsfeld/pantheon-extras`):

1. `publish.sh` downloads any `.deb` from those releases that the pool on
   `gh-pages` lacks, keeps the newest three versions of each package, and
   regenerates and signs the indexes with `apt-ftparchive` and the
   `APT_SIGNING_KEY` secret. The `.deb`s in the pool are the only state.
2. It pushes `gh-pages`, which GitHub Pages serves.
3. `verify` waits for Pages to serve the new `InRelease`, installs everything
   in a clean elementary OS 8 container with `apt-get update --error-on=any`,
   and checks that each package replaced or installed what it should.

Polling keeps every credential in this repo. Sources are listed in `sources`;
the site and key are in `site/`. Its pages read package versions
from the repo's `Packages` index, so they need no edit for a new build.

## The site

Plain files, no build step. `site/index.html` is the collection and the install steps, and
each extra has its own page, `site/<name>/index.html`. To add one: its page, an icon in
`site/icons/` (elementary style: thin darker edge, light line inside it, soft shadow), its card and its checkbox in `site/index.html`, its line and package name in
`site/install.sh`, and the `verify` job. A card's `id` sends links from the old one-page site,
such as `#search`, to its page.

Screenshots in `site/screenshots/` come from a private headless Gala with the
packaged dock and Terminal, using the dock's `DOCK_ZOOM_AT` and
`DOCK_STACKS_OPEN` test hooks. The tiling page has a drawing instead.
Run the dock there with `GDK_DEBUG=no-portals`: otherwise GTK takes the icon
theme from the settings portal, which answers Adwaita, not the session's
`elementary`, and Terminal's `utilities-terminal` falls back to a white
symbolic outline.
