# 🟣 CursedMacro

🇬🇧 [English](README.md) · 🇩🇪 Deutsch

**Der Macro für Bee Swarm Simulator** · AutoHotkey v2

Farmen auf Autopilot, eigene Macros aufnehmen, abspielen und als **Code mit Freunden teilen** – alles in einem modernen, dunklen Menü.

> CursedMacro arbeitet **ausschließlich mit Tastatur- und Mauseingaben**, genau wie ein Spieler. Er greift nicht in das Spiel oder den Arbeitsspeicher ein.

---

## ✨ Funktionen

### 🌻 Farmen
| | |
|---|---|
| **Weg-Rekorder** | Lauf den Weg vom Hive zum Feld einmal selbst – CursedMacro läuft ihn danach immer nach |
| **5 Felder** | Bis zu 5 Wege speichern, umbenennen und mit **Feld-Rotation** abwechselnd farmen |
| **Reset zum Hive** | Zurück zum Hive per Charakter-Reset, dann automatisch Honig machen (`E`) |
| **5 Laufmuster** | Zickzack, Schlange, Quadrat, Diagonal, Kreuz – in drei Größen |
| **Auto-Klick & Sprinkler** | Sammelt zusätzlich mit dem Werkzeug und setzt 1–4 Sprinkler |
| **Hotbar** | Slots 1–7 automatisch alle X Sekunden drücken |
| **Auto-Stop** | Stoppt nach X Minuten |

### 🎬 Macros
| | |
|---|---|
| **Bibliothek** | 14 vorgefertigte Macros + deine eigenen – auswählen, **Play** drücken |
| **Aufnehmen** | Tasten und Mausklicks aufnehmen, Namen geben, fertig |
| **Macro-Codes** | Jedes Macro wird zu einem Code wie `CURSED1-…` – verschicken, einfügen, fertig |
| **Abspielen** | Beliebig oft oder endlos wiederholen, Tempo 25–300 % |

**Vorgefertigt:** Anti-AFK · Auto-Klicker · Sammeln (5 Muster) · Sammeln + Klicken · Kreis laufen · Honig machen · Reset zum Hive · Hotbar 1–7 · Sprinkler setzen · Springend vorwärts

### 🖥️ Programm
Dashboard mit Statistik · Status-Leiste im Spiel · Discord-Benachrichtigungen · Protokoll · 5 Akzentfarben · Töne an/aus

## 🔒 Sicherheit bei Codes

Codes von anderen Leuten können **nur normale Spieltasten** drücken (Buchstaben, Zahlen, Leertaste, Shift, Strg, Tab, Enter, Esc, Pfeile) und im Roblox-Fenster klicken. Windows-Taste, Alt, F-Tasten & Co. werden abgelehnt. Außerdem **stoppt das Abspielen sofort**, wenn Roblox nicht mehr im Vordergrund ist – ein Macro kann also nie in andere Programme tippen. Jeder Code hat eine Prüfsumme, kaputte Codes werden erkannt.

## 📦 Installation

1. **AutoHotkey v2** installieren: <https://www.autohotkey.com> (Version **2.0**, nicht 1.1)
2. Repository herunterladen (`Code` → `Download ZIP`) und entpacken
3. `CursedMacro.ahk` doppelklicken

## 🚀 Schnellstart

**Farmen:**
1. **Felder** → bei einem Feld **„Aufnehmen“** → nach dem Piepton zum Feld laufen → **`F4`**
2. **Sammeln** → Muster und Sammelzeit einstellen
3. In Bee Swarm Simulator **`F1`**

**Eigenes Macro:**
1. **Aufnehmen** → **„Aufnahme starten“** → im Spiel spielen → **`F4`** → Namen eingeben
2. **Bibliothek** → Macro auswählen → **`F5`**

**Code teilen / einlösen:**
- Teilen: **Bibliothek** → **„Code kopieren“** → in Discord einfügen
- Einlösen: Code kopieren → **Codes** → **„Aus Zwischenablage einfügen“** → **„Zur Bibliothek hinzufügen“**

## ⌨️ Hotkeys

| Taste | Funktion |
|------:|----------|
| `F1`  | Farmen starten |
| `F2`  | Pause / Weiter |
| `F3`  | Alles stoppen |
| `F4`  | Aufnahme beenden / Weg aufnehmen |
| `F5`  | Gewähltes Macro abspielen / stoppen |

## 🛠️ Probleme?

| Problem | Lösung |
|---------|--------|
| Charakter bewegt sich nicht | Roblox muss das aktive Fenster sein – einmal ins Spiel klicken |
| „Roblox nicht gefunden“ | Bee Swarm Simulator muss geöffnet sein |
| Läuft am Feld vorbei | Weg neu aufnehmen, dabei Kamera nicht drehen |
| Verlässt beim Sammeln das Feld | Kleinere Mustergröße oder richtigen Walkspeed einstellen |
| Code wird nicht angenommen | Er wurde beim Kopieren abgeschnitten – komplett neu kopieren |

## 📁 Aufbau

```
CursedMacro.ahk          Hauptdatei (starten)
lib/
  Theme.ahk              Farben und Schriften
  UI.ahk                 Bausteine: Buttons, Schalter, Regler, Auswahl
  MainGui.ahk            Fenster, Seitenleiste, Karten, Meldungen
  Macro.ahk              Farmen (Ablauf der Runden)
  Move.ahk               Tasten, Reset, Sprinkler, Auto-Klick
  Patterns.ahk           Laufmuster
  Recorder.ahk           Wege zum Feld aufnehmen
  MacroRecorder.ahk      Eigene Macros aufnehmen
  Player.ahk             Macros abspielen
  Library.ahk            Macro-Bibliothek
  Prefabs.ahk            Vorgefertigte Macros
  Codec.ahk              Macro-Codes (Base64 + Prüfsumme)
  Settings.ahk           Einstellungen
  Logger.ahk             Protokoll
  Webhook.ahk            Discord
  Overlay.ahk            Status-Leiste im Spiel
  pages/                 Die einzelnen Seiten des Menüs
macros/                  Deine eigenen Macros (wird automatisch angelegt)
```

## ⚠️ Hinweis

Nutzung auf eigene Verantwortung. Dieses Projekt steht in keiner Verbindung zu Roblox oder Onett (Entwickler von Bee Swarm Simulator).

## 📄 Lizenz

[MIT](LICENSE)
