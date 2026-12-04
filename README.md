> **Developer notes:** This project is still a work in progress and is not perfect. There is plenty of room for future improvements, and some features may behave differently or fail to work on certain Linux distributions (for example, romanization or translation features may not work out of the box on Fedora depending on available packages and environment setup).
>
> Various distro/OS can run this but for the smoothest experience, it is recommended to run this on **Arch Linux** (or an Arch-based distro) with a Wayland compositor such as **Hyprland**, `playerctl`, `procps-ng` (`pgrep`), and the romanization packages installed as covered in the Installation section. Even so, the core TUI is designed to be plug-and-play without complicated extra setup.

# yons-lyrics-tui

A terminal lyrics display built with Python and `curses`, featuring a block pixel display mode, progressive karaoke sweep (`FLOW`), and optional Latin romanization for non-Latin scripts. It scales to a fullscreen terminal or a quarter-screen window.

Command name: `lyrics-tui`

## Compatibility and Lyrics Fetching

`lyrics-tui` works with media sources exposed through MPRIS (`playerctl`) and active browser sessions (detected via `pgrep`), including:

- YouTube (via browser)
- YouTube Music (via browser or desktop client)
- Spotify (desktop client or web player)
- Local media players (such as local music players exposing MPRIS metadata)

Synced lyrics are fetched from LRCLIB (`lrclib.net`) as long as the track is available in its lyrics database/library.

## Screenshots

**Lyrics that are already in Latin script**:

<p align="center">
  <img src="screenshots/pixel-mode.png" alt="PIXEL mode with FLOW sweep in yons-lyrics-tui" width="420" />
  <img src="screenshots/normal-flow.png" alt="NORMAL mode with FLOW sweep in yons-lyrics-tui" width="420" />
</p>

<p align="center">
  <img src="screenshots/normal-no-flow.png" alt="NORMAL mode with FLOW turned off in yons-lyrics-tui" width="420" />
</p>

1. `pixel-mode.png`: `PIXEL` and `FLOW` with the purple accent. The long line wraps onto three rows of big blocks, the sweep is just reaching the end of "YOUR" (purple is sung, grey is still coming), and the next line previews at the bottom.
2. `normal-flow.png`: `NORMAL` and `FLOW`. The full list is visible, the arrow marks the active line, `(intro)` shows before the first lyric, and the `• • •` row marks an instrumental gap. `L: Latin` is struck through because there's nothing to convert.
3. `normal-no-flow.png`: `NORMAL` with `FLOW` off (the header only says `[NORMAL]`) and the red accent. The whole active line is highlighted at once instead of sweeping.

**Non-Latin lyrics**:

<p align="center">
  <img src="screenshots/normal-japanese.png" alt="NORMAL mode showing original Japanese lyrics in yons-lyrics-tui" width="420" />
  <img src="screenshots/latin-romaji.png" alt="Latin romanization active on Japanese lyrics in yons-lyrics-tui" width="420" />
</p>

<p align="center">
  <img src="screenshots/pixel-romaji.png" alt="PIXEL mode showing romanized Japanese lyrics in yons-lyrics-tui" width="420" />
</p>

4. `normal-japanese.png`: the original Japanese in `NORMAL` mode with the red accent. `L: Latin` is active because there's non-Latin text to convert.
5. `latin-romaji.png`: the same song after pressing `L`. Kanji and kana turn into romaji, here with the purple accent.
6. `pixel-romaji.png`: `PIXEL` mode on the same song. It shows the romanized line automatically, and the `L` hint isn't in the header since the toggle only matters in `NORMAL` mode.

## Foundation and How It Works

`yons-lyrics-tui` is built on **Python 3** and the standard library **`curses`** module for terminal rendering and keyboard handling.

At a high level, the loop works like this:

1. **Playback tracking**: Queries media players over MPRIS using `playerctl` (and checks active browser processes with `pgrep` from `procps-ng` / `procps` when needed) to read the current track title, artist, playback position, and play/pause state.
2. **Lyrics lookup**: Fetches timed/synced lyrics based on the active track metadata so lines follow playback progress.
3. **Romanization (optional)**: When non-Latin characters are detected, converts Japanese, Korean, or Chinese text into Latin script using optional romanization libraries (`cutlet`, `korean-romanizer`, `pypinyin`). In `NORMAL` mode this is controlled by `L: Latin`. In `PIXEL` mode the romanized text is what gets drawn.
4. **Screen rendering**: Draws the border, header controls, playback status, and active lyric line in either `PIXEL` mode or `NORMAL` mode, applying progressive `FLOW` sweep highlights as time advances.

## Features

1. **Two display modes (`M`)**: Switch between large block `PIXEL` rendering (with next line preview) and a scrollable `NORMAL` list view.
2. **Karaoke progress sweep (`F`)**: Toggle progressive character/word highlight (`FLOW`) along the active lyric line. With it off, the whole active line is highlighted at once.
3. **Latin romanization (`L`)**: Convert Japanese, Korean, and Chinese lyrics to Latin reading in `NORMAL` mode when non-Latin text is present. The hint is struck through in the header when there's nothing to convert, and hidden in `PIXEL` mode, which always shows the Latin version of non-Latin lyrics.
4. **Accent color cycling (`C`)**: Switch between built-in accent colors live while running.
5. **Sync offset adjustment (`←` / `→`)**: Nudge lyric timing backward or forward in `-0.5s` / `+0.5s` steps, or press `R` to reload lyrics and reset the manual offset.
6. **Fullscreen and quarter-screen support**: The layout works in a fullscreen terminal as well as a 1/4 screen window, so it can sit in a corner while you do other things.

Romanization output comes straight from the optional libraries, so a few readings can occasionally be off. That's the library guessing, not the TUI.

## Requirements

1. **Python 3** (with `curses` support)
2. **`playerctl`** for MPRIS media player status and position
3. **`pgrep`** (`procps-ng` / `procps`) for browser session detection

Optional romanization packages:

1. `cutlet` (Japanese to romaji)
2. `korean-romanizer` (Korean to Latin)
3. `pypinyin` (Chinese to pinyin)

## Installation

Clone the repository, install the core dependencies and romanization packages, and run the installer script:

```bash
# 1. Install system requirements
sudo pacman -S python playerctl procps-ng python-pip

# 2. Clone and install the TUI
git clone https://github.com/Yonazahran-YMR/yons-lyrics-tui.git
cd yons-lyrics-tui
./install.sh

# 3. Install the optional romanization libraries (including unidic-lite for cutlet)
pip install --user --break-system-packages cutlet unidic-lite korean-romanizer pypinyin

```
Make sure `~/.local/bin` is in your `PATH`, then run:
```bash
lyrics-tui
```

## Keybinds

| Key | Action |
|---|---|
| `M` | Toggle `PIXEL` / `NORMAL` display mode |
| `F` | Toggle `FLOW` progress sweep |
| `C` | Cycle accent color |
| `L` | Toggle Latin romanization (`NORMAL` mode, when non-Latin characters exist) |
| `←` / `→` | Adjust sync offset (`-0.5s` / `+0.5s`) |
| `R` | Reload lyrics and reset sync offset |
| `Q` | Quit |

## Customizing Colors

* **Quick switch**: Press `C` inside `lyrics-tui` to cycle through the available accent colors on the fly. The screenshots above show a few of them (purple, red, blue).
* **Permanent color edits**: Open `lyrics-tui` in your editor and update the color definitions/palette used by the accent and highlight styles. If you run `./install.sh` again later, it copies `lyrics-tui` to `~/.local/bin/lyrics-tui`, so keep your changes in the repository copy before reinstalling or just ask AI how to. (Layout and UI structure customization are up to you.)
