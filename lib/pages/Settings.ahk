; =====================================================================
;  Seite: Einstellungen
; =====================================================================
class PageSettings {
    static C := Map()

    static Build() {
        x := MainGui.CX
        w := MainGui.CW
        cw := w - 36
        MainGui.BeginPage("Einstellungen", "Einstellungen", "Alle Änderungen werden sofort gespeichert")

        MainGui.Card(x, 80, w, 216, "Spiel")
        UI.Label(18, 50, 400, "Laufgeschwindigkeit (Walkspeed aus deinen Stats)")
        UI.Stepper(18 + cw - 158, 50, "WalkSpeed", 1, 1, 100)
        UI.Label(18, 90, 400, "Warten nach Reset (bis du am Hive stehst)")
        UI.Stepper(18 + cw - 158, 90, "RespawnSec", 1, 1, 30, "s")
        UI.Label(18, 130, 400, "Umwandeln-Zeit am Hive")
        UI.Stepper(18 + cw - 158, 130, "ConvertSec", 5, 0, 900, "s")
        UI.Toggle(18, 170, "PressE", "Am Hive E drücken (Honig machen)", cw - 66)

        MainGui.Card(x, 310, w, 290, "Programm")
        UI.Toggle(18, 50, "AlwaysOnTop", "Fenster immer im Vordergrund", cw - 66)
        UI.Toggle(18, 88, "Overlay", "Status-Leiste im Spiel anzeigen", cw - 66)
        UI.Toggle(18, 126, "Sounds", "Töne abspielen", cw - 66)
        UI.Label(18, 166, 400, "Automatisch stoppen nach")
        UI.Stepper(18 + cw - 158, 166, "AutoStopMin", 15, 0, 1440, "min", "Aus")
        UI.Label(18, 206, 400, "Akzentfarbe")
        UI.Selector(18 + cw - 218, 206, "AccentName", Theme.AccentNames)
        this.C["Restart"] := UI.Text("x18 y246 w" (cw - 150) " h30 +0x200", "", Theme.Yellow, 9)
        this.C["RestartBtn"] := UI.Button(18 + cw - 140, 246, 140, 30, "Neu starten", (*) => Reload(), "accent", 9)
        this.C["RestartBtn"].Visible := false
    }

    static AccentChanged() {
        this.C["Restart"].Value := "Neue Farbe wird nach einem Neustart übernommen."
        this.C["RestartBtn"].Visible := true
    }
}
