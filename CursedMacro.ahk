; =====================================================================
;  CursedMacro
;  Ein Macro für Bee Swarm Simulator (Roblox): Farmen, eigene Macros
;  aufnehmen, abspielen und als Code teilen.
;  Arbeitet ausschließlich mit Tastatur- und Mauseingaben –
;  kein Eingriff in das Spiel oder in den Arbeitsspeicher.
;
;  F1 Farmen   F2 Pause   F3 Alles stoppen   F4 Aufnahme   F5 Macro abspielen
; =====================================================================
#Requires AutoHotkey v2.0
#SingleInstance Force

SendMode "Event"
SetKeyDelay 25, 25
CoordMode "Mouse", "Screen"

#Include %A_ScriptDir%\lib\Theme.ahk
#Include %A_ScriptDir%\lib\Settings.ahk
#Include %A_ScriptDir%\lib\Logger.ahk
#Include %A_ScriptDir%\lib\UI.ahk
#Include %A_ScriptDir%\lib\Move.ahk
#Include %A_ScriptDir%\lib\Patterns.ahk
#Include %A_ScriptDir%\lib\Recorder.ahk
#Include %A_ScriptDir%\lib\Webhook.ahk
#Include %A_ScriptDir%\lib\Overlay.ahk
#Include %A_ScriptDir%\lib\Macro.ahk
#Include %A_ScriptDir%\lib\Codec.ahk
#Include %A_ScriptDir%\lib\Prefabs.ahk
#Include %A_ScriptDir%\lib\Library.ahk
#Include %A_ScriptDir%\lib\Player.ahk
#Include %A_ScriptDir%\lib\MacroRecorder.ahk
#Include %A_ScriptDir%\lib\MainGui.ahk
#Include %A_ScriptDir%\lib\pages\Dashboard.ahk
#Include %A_ScriptDir%\lib\pages\Fields.ahk
#Include %A_ScriptDir%\lib\pages\Gather.ahk
#Include %A_ScriptDir%\lib\pages\Hotbar.ahk
#Include %A_ScriptDir%\lib\pages\Library.ahk
#Include %A_ScriptDir%\lib\pages\Record.ahk
#Include %A_ScriptDir%\lib\pages\Codes.ahk
#Include %A_ScriptDir%\lib\pages\Settings.ahk
#Include %A_ScriptDir%\lib\pages\Discord.ahk
#Include %A_ScriptDir%\lib\pages\Log.ahk
#Include %A_ScriptDir%\lib\pages\Info.ahk

; Ältere Version (BSS Farm Macro) beenden, falls sie noch läuft –
; sonst wären die F-Tasten doppelt belegt
DetectHiddenWindows true
SetTitleMatchMode 2
for oldName in ["\BSSMacro.ahk", "\BSS_Macro.ahk"] {
    if WinExist(oldName " ahk_class AutoHotkey")
        WinClose(oldName " ahk_class AutoHotkey")
}
DetectHiddenWindows false

Settings.Load()
Library.Load()
MainGui.Build()
Logger.Add("CursedMacro v" MainGui.Version " bereit  ·  " Library.Count() " Macros in der Bibliothek")
IniWrite(A_Now, Settings.File, "Info", "LastStart")   ; Start erfolgreich
OnExit(OnCursedExit)

OnCursedExit(*) {
    Move.ReleaseAll()
    Player.ReleaseAll()
    return 0
}

; Farmen und Macro stoppen, Aufnahme abbrechen
StopAll() {
    wasBusy := Macro.Running || Player.Running || MacroRecorder.Active || Recorder.Active
    Macro.Stop()
    Player.Stop("Gestoppt")
    if MacroRecorder.Active
        MacroRecorder.Cancel()
    if Recorder.Active
        Recorder.Stop()
    if !wasBusy
        MainGui.Toast("Es läuft gerade nichts")
}

F1::Macro.Start()
F2::Macro.TogglePause()
F3::StopAll()
F4:: {
    if MacroRecorder.Active
        MacroRecorder.Stop()
    else
        Recorder.Toggle()
}
F5::Player.Toggle()
