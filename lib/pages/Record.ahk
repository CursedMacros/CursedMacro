; =====================================================================
;  Seite: Macro aufnehmen
; =====================================================================
class PageRecord {
    static C := Map()

    static Build() {
        x := MainGui.CX
        w := MainGui.CW
        cw := w - 36
        MainGui.BeginPage("Aufnehmen", "Macro aufnehmen", "Nimm deine Tasten und Klicks auf und spiel sie beliebig oft ab")

        MainGui.Card(x, 80, w, 262, "Neue Aufnahme")
        UI.Text("x18 y46 w" cw " h40", "1.  Bee Swarm Simulator öffnen     2.  „Aufnahme starten“ klicken     3.  Im Spiel spielen     4.  F4 drücken und Namen eingeben", Theme.Muted, 9)
        UI.Toggle(18, 94, "RecMouse", "Mausklicks im Roblox-Fenster aufnehmen", cw - 66)
        UI.Toggle(18, 132, "RecCountdown", "3 Sekunden Countdown vor dem Start", cw - 66)
        this.C["Btn"] := UI.Button(18, 186, 240, 48, "Aufnahme starten", (*) => MacroRecorder.Toggle(), "accent", 11)
        this.C["Live"] := UI.Text("x274 y186 w" (cw - 256) " h48 +0x200", "", Theme.Muted, 10, Theme.FontSemi)

        MainGui.Card(x, 356, w, 244, "Was wird aufgenommen?")
        info := "✔   Tasten A–Z und 0–9, Leertaste, Shift, Strg, Tab, Enter, Esc und Pfeiltasten`n"
            . "✔   Mausklicks (links und rechts) im Roblox-Fenster – passt sich an jede Fenstergröße an`n"
            . "✔   Die genaue Zeit zwischen allen Aktionen`n`n"
            . "✘   F-Tasten (F1–F5 steuern den Macro)`n"
            . "✘   Mausbewegungen ohne Klick und Kamera-Drehen`n`n"
            . "Fertige Aufnahmen landen in der Bibliothek. Von dort kannst du sie abspielen, umbenennen oder als Code teilen."
        UI.Text("x18 y48 w" cw " h180", info, Theme.Text, 9, Theme.FontSymbol)
        this.Refresh()
    }

    static Refresh() {
        if !this.C.Has("Btn")
            return
        if MacroRecorder.Active {
            this.C["Btn"].Value := "Aufnahme beenden  (F4)"
            UI.SetKind(this.C["Btn"], "red")
        } else {
            this.C["Btn"].Value := "Aufnahme starten"
            UI.SetKind(this.C["Btn"], "accent")
            this.SetLive("Bereit – deine Aufnahme wird in der Bibliothek gespeichert", Theme.Muted)
        }
    }

    static SetLive(txt, color) {
        if !this.C.Has("Live")
            return
        this.C["Live"].Value := txt
        this.C["Live"].SetFont("c" color)
    }
}
