<p align="center">
  <img src="https://github.com/CursedMacros.png?size=280" width="140" alt="CursedMacro logo">
</p>

<h1 align="center">CursedMacro</h1>

<p align="center">
  <b>A free farm macro for Bee Swarm Simulator</b> · AutoHotkey v2<br>
  🇬🇧 English · 🇩🇪 <a href="README.de.md">Deutsch</a>
</p>

Farm on autopilot, record your own macros, play them back and **share them with friends as a code**, all from one clean dark menu.

> CursedMacro **only sends keyboard and mouse input**, exactly like a player would. It does not touch the game, its files or its memory.

> **Note:** the menu is currently in German. An English UI is planned.

---

## ✨ Features

### 🌻 Farming
| | |
|---|---|
| **Route recorder** | Walk from your hive to a field once and CursedMacro repeats the route every time |
| **5 fields** | Save up to 5 routes, rename them and farm them in turn with **field rotation** |
| **Reset to hive** | Goes back to the hive via character reset, then makes honey (`E`) |
| **5 gather patterns** | Zigzag, Snake, Square, Diagonal, Cross, each in three sizes |
| **Auto-click & sprinklers** | Collects with your tool while walking and places 1–4 sprinklers |
| **Hotbar** | Presses slots 1–7 every X seconds |
| **Auto-stop** | Stops after X minutes |

### 🎬 Macros
| | |
|---|---|
| **Library** | 14 ready-made macros plus your own: pick one, press **Play** |
| **Record** | Records keys and mouse clicks, give it a name, done |
| **Macro codes** | Every macro becomes a code like `CURSED1-…`: send it, paste it, done |
| **Playback** | Repeat any number of times or endlessly, speed 25–300 % |

**Ready-made:** Anti-AFK · Auto Clicker · Gather (5 patterns) · Gather + Click · Walk in Circles · Make Honey · Reset to Hive · Hotbar 1–7 · Place Sprinkler · Jump Forward

### 🖥️ App
Dashboard with stats · in-game status bar · Discord notifications (webhook) · activity log · 5 accent colors · sounds on/off

## 🔒 Safe codes

Codes from other people can **only press normal game keys** (letters, numbers, space, Shift, Ctrl, Tab, Enter, Esc, arrow keys) and click inside the Roblox window. The Windows key, Alt, F-keys and similar are rejected. Playback also **stops immediately** when Roblox is no longer the active window, so a macro can never type into other programs. Every code has a checksum, so broken codes are detected.

## 📦 Installation

1. Install **AutoHotkey v2**: <https://www.autohotkey.com> (version **2.0**, not 1.1)
2. Download this repository (`Code` → `Download ZIP`) or the ZIP from **Releases**, then unzip it
3. Double-click `CursedMacro.ahk`

## 🚀 Quick start

**Farming:**
1. **Felder** (Fields) → **„Aufnehmen“** (Record) on a field → after the beep, walk to the field → **`F4`**
2. **Sammeln** (Gather) → choose a pattern and gather time
3. In Bee Swarm Simulator press **`F1`**

**Your own macro:**
1. **Aufnehmen** (Record) → **„Aufnahme starten“** (Start recording) → play → **`F4`** → enter a name
2. **Bibliothek** (Library) → select the macro → **`F5`**

**Share / redeem a code:**
- Share: **Bibliothek** → **„Code kopieren“** (Copy code) → paste it in Discord
- Redeem: copy the code → **Codes** → **„Aus Zwischenablage einfügen“** (Paste from clipboard) → **„Zur Bibliothek hinzufügen“** (Add to library)

## ⌨️ Hotkeys

| Key | Action |
|----:|--------|
| `F1` | Start farming |
| `F2` | Pause / resume |
| `F3` | Stop everything |
| `F4` | Stop recording / record route |
| `F5` | Play / stop the selected macro |

## 🛠️ Troubleshooting

| Problem | Fix |
|---------|-----|
| Character doesn't move | Roblox must be the active window, click into the game once |
| "Roblox nicht gefunden" (Roblox not found) | Bee Swarm Simulator must be open |
| Walks past the field | Record the route again without turning the camera |
| Leaves the field while gathering | Choose a smaller pattern size or set the right walk speed |
| Code is not accepted | It was cut off while copying, copy the whole code again |

## 📁 Structure

```
CursedMacro.ahk          Main file (start this)
lib/
  Theme.ahk              Colors and fonts
  UI.ahk                 Building blocks: buttons, toggles, sliders
  MainGui.ahk            Window, sidebar, cards, toasts
  Macro.ahk              Farming loop
  Move.ahk               Keys, reset, sprinklers, auto-click
  Patterns.ahk           Gather patterns
  Recorder.ahk           Records routes to fields
  MacroRecorder.ahk      Records your own macros
  Player.ahk             Plays macros back
  Library.ahk            Macro library
  Prefabs.ahk            Ready-made macros
  Codec.ahk              Macro codes (Base64 + checksum)
  Settings.ahk           Settings
  Logger.ahk             Activity log
  Webhook.ahk            Discord
  Overlay.ahk            In-game status bar
  pages/                 The pages of the menu
macros/                  Your own macros (created automatically)
```

## ⚠️ Disclaimer

Use at your own risk. This project is not affiliated with Roblox or Onett (the developer of Bee Swarm Simulator).

## 📄 License

[MIT](LICENSE)
