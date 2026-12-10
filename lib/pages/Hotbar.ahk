; =====================================================================
;  Seite: Hotbar
; =====================================================================
class PageHotbar {
    static Build() {
        x := MainGui.CX
        w := MainGui.CW
        MainGui.BeginPage("Hotbar", "Hotbar", "Drückt Slots automatisch beim Sammeln – z. B. für Items oder Fähigkeiten")

        MainGui.Card(x, 80, w, 392, "Slots")
        Loop 7
            this.Row(A_Index, 50 + (A_Index - 1) * 46)

        MainGui.Card(x, 486, w, 114)
        UI.Text("x18 y16 w" (w - 36) " h80", "Die Slots werden nur beim Sammeln gedrückt – beim ersten Mal sofort, danach im eingestellten Abstand.`n`nTipp: Den Sprinkler-Slot hier nicht einschalten, der wird automatisch gesetzt.", Theme.Muted, 9)
    }

    static Row(i, y) {
        cw := MainGui.CW - 36
        UI.Toggle(18, y, "Hotbar" i "On", "Slot " i, 200)
        UI.Label(318, y, 120, "drücken alle")
        UI.Stepper(18 + cw - 158, y, "Hotbar" i "Sec", 5, 5, 3600, "s")
    }
}
