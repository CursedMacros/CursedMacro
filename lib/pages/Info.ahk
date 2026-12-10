; =====================================================================
;  Seite: Info
; =====================================================================
class PageInfo {
    static Build() {
        x := MainGui.CX
        w := MainGui.CW
        cw := w - 36
        MainGui.BeginPage("Info", "Info", "CursedMacro v" MainGui.Version " – Macro für Bee Swarm Simulator")

        MainGui.Card(x, 80, w, 300, "So funktioniert es")
        txt := "FARMEN`n"
            . "1.   „Felder“: Weg vom Hive zum Feld aufnehmen (Aufnehmen → am Ziel F4)`n"
            . "2.   „Sammeln“: Muster und Sammelzeit einstellen`n"
            . "3.   In Bee Swarm Simulator F1 drücken`n"
            . "      Ablauf: Reset → Umwandeln → Weg zum Feld → Sprinkler → Sammeln`n`n"
            . "MACROS`n"
            . "•   „Bibliothek“: vorgefertigte und eigene Macros abspielen (F5)`n"
            . "•   „Aufnehmen“: eigene Tasten und Klicks aufnehmen`n"
            . "•   „Codes“: Macros als Code teilen oder Codes von Freunden einlösen"
        UI.Text("x18 y48 w" cw " h236", txt, Theme.Text, 9)

        MainGui.Card(x, 394, w, 206, "Hotkeys & Hinweis")
        UI.Text("x18 y48 w" cw " h88", "F1  Farmen starten          F2  Pause / Weiter          F3  Alles stoppen`nF4  Aufnahme beenden / Weg aufnehmen          F5  Macro abspielen / stoppen`n`nCursedMacro arbeitet nur mit Tastatur- und Mauseingaben – genau wie ein Spieler. Er greift nicht in das Spiel ein. Nutzung auf eigene Verantwortung.", Theme.Muted, 9)
        UI.Button(18, 148, 200, 36, "Ordner öffnen", (*) => Run(A_ScriptDir))
    }
}
