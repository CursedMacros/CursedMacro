; =====================================================================
;  Seite: Protokoll
; =====================================================================
class PageLog {
    static C := Map()

    static Build() {
        x := MainGui.CX
        w := MainGui.CW
        MainGui.BeginPage("Protokoll", "Protokoll", "Alles, was CursedMacro gemacht hat")
        MainGui.Card(x, 80, w, 520)
        this.C["Log"] := UI.Text("x18 y18 w" (w - 36) " h432", "", Theme.Text, 9, Theme.FontMono, Theme.Field)
        UI.Button(18, 466, 140, 36, "Leeren", (*) => Logger.Clear())
    }

    static Refresh() {
        if this.C.Has("Log")
            this.C["Log"].Value := MainGui.Indent(Logger.Last(28))
    }
}
