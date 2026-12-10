; =====================================================================
;  Seite: Sammeln
; =====================================================================
class PageGather {
    static Build() {
        x := MainGui.CX
        w := MainGui.CW
        cw := w - 36             ; Breite innerhalb der Karte
        MainGui.BeginPage("Sammeln", "Sammeln", "Wie dein Charakter im Feld läuft und sammelt")

        MainGui.Card(x, 80, w, 176, "Laufmuster")
        UI.Label(18, 50, 300, "Muster")
        UI.Selector(18 + cw - 218, 50, "Pattern", Patterns.List)
        UI.Label(18, 90, 300, "Mustergröße")
        UI.Selector(18 + cw - 218, 90, "PatternSize", Patterns.Sizes)
        UI.Label(18, 130, 300, "Sammelzeit pro Runde")
        UI.Stepper(18 + cw - 158, 130, "GatherSec", 10, 10, 3600, "s")

        MainGui.Card(x, 270, w, 216, "Extras")
        UI.Toggle(18, 50, "AutoClick", "Auto-Klick mit dem Sammler", cw - 66)
        UI.Toggle(18, 90, "Sprinkler", "Sprinkler setzen, wenn ich im Feld ankomme", cw - 66)
        UI.Label(18, 130, 300, "Sprinkler-Taste (Hotbar-Slot)")
        UI.Selector(18 + cw - 128, 130, "SprinklerKey", ["1", "2", "3", "4", "5", "6", "7"], 60)
        UI.Label(18, 170, 300, "Anzahl Sprinkler")
        UI.Stepper(18 + cw - 158, 170, "SprinklerCount", 1, 1, 4)

        MainGui.Card(x, 500, w, 100)
        UI.Text("x18 y16 w" cw " h70", "Tipp: Verlässt dein Charakter beim Sammeln das Feld, wähle eine kleinere Mustergröße oder stell unter „Einstellungen“ deinen richtigen Walkspeed ein. Die Muster heben sich auf – du bleibst ungefähr an derselben Stelle.", Theme.Muted, 9)
    }
}
