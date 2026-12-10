; =====================================================================
;  Seite: Dashboard
; =====================================================================
class PageDashboard {
    static C := Map()

    static Build() {
        x := MainGui.CX
        w := MainGui.CW
        MainGui.BeginPage("Dashboard", "Dashboard", "Willkommen bei CursedMacro – hier steuerst du alles")

        ; --- Status + Steuerung ---
        MainGui.Card(x, 80, w, 132)
        this.C["Dot"] := UI.Text("x18 y16 w22 h30 +0x200", "●", Theme.Muted, 14, Theme.FontSymbol)
        this.C["Status"] := UI.Text("x44 y16 w" (w - 62) " h30 +0x200", "Bereit", Theme.Text, 13, Theme.FontSemi)
        this.C["Sub"] := UI.Text("x44 y46 w" (w - 62) " h20", "", Theme.Muted, 9)
        bw := (w - 36 - 24) // 3
        UI.Button(18, 80, bw, 38, "Farmen starten  (F1)", (*) => Macro.Start(), "accent")
        this.C["PauseBtn"] := UI.Button(18 + bw + 12, 80, bw, 38, "Pause  (F2)", (*) => Macro.TogglePause())
        UI.Button(18 + 2 * (bw + 12), 80, bw, 38, "Alles stoppen  (F3)", (*) => StopAll(), "red")

        ; --- Statistik ---
        MainGui.Card(x, 226, w, 118)
        tiles := [["Time", "Laufzeit"], ["Rounds", "Runden"], ["Avg", "Ø pro Runde"], ["Total", "Runden gesamt"]]
        tw := (w - 36 - 36) // 4
        for i, t in tiles {
            tx := 18 + (i - 1) * (tw + 12)
            this.C[t[1]] := UI.Text("x" tx " y18 w" tw " h46 Center +0x200", "–", Theme.Text, 16, Theme.FontSemi, Theme.Field)
            UI.Text("x" tx " y64 w" tw " h34 Center", t[2], Theme.Muted, 8, Theme.Font, Theme.Field)
        }
        this.C["Time"].Value := "00:00:00"

        ; --- Aktivität ---
        MainGui.Card(x, 358, w, 242, "Letzte Aktivität")
        this.C["Log"] := UI.Text("x18 y48 w" (w - 36) " h176", "", Theme.Muted, 9, Theme.FontMono, Theme.Field)
        this.UpdateSub()
    }

    static SetStatus(txt) {
        if this.C.Has("Status")
            this.C["Status"].Value := txt
    }

    static StatusText() {
        return this.C.Has("Status") ? this.C["Status"].Value : ""
    }

    static SetState(state, color) {
        if !this.C.Has("Dot")
            return
        this.C["Dot"].SetFont("c" color)
        this.C["PauseBtn"].Value := (state = "paused") ? "Weiter  (F2)" : "Pause  (F2)"
        this.UpdateSub()
    }

    static UpdateSub() {
        if !this.C.Has("Sub")
            return
        p := (Macro.Running && Macro.Profile) ? Macro.Profile : Integer(Settings.Num("ActiveProfile"))
        txt := "Feld: " Settings.ProfileName(p) "   ·   Muster: " Settings.Get("Pattern") "   ·   Sammelzeit: " Integer(Settings.Num("GatherSec")) " s"
        if Player.Running
            txt := "Macro: " Player.Current.name
        this.C["Sub"].Value := txt
    }

    static Tick() {
        if !this.C.Has("Time")
            return
        if Macro.Running
            this.C["Time"].Value := MainGui.Duration(A_TickCount - Macro.StartTick)
        this.C["Rounds"].Value := Macro.Rounds
        this.C["Avg"].Value := (Macro.Rounds > 0) ? MainGui.Duration(Macro.RoundSum / Macro.Rounds) : "–"
        this.C["Total"].Value := Integer(Settings.Num("TotalRounds"))
        this.UpdateSub()
    }

    static RefreshLog() {
        if this.C.Has("Log")
            this.C["Log"].Value := MainGui.Indent(Logger.Last(11))
    }
}
