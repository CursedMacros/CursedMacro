; =====================================================================
;  Overlay – kleine Statusleiste oben im Bildschirm (durchklickbar)
; =====================================================================
class Overlay {
    static G := 0
    static Dot := 0
    static Label := 0

    static Create() {
        g := Gui("+AlwaysOnTop -Caption +ToolWindow +E0x20", "CursedMacro Overlay")
        g.BackColor := Theme.Side
        g.SetFont("s12 c" Theme.Muted, Theme.FontSymbol)
        this.Dot := g.Add("Text", "x12 y6 w18 h22 Background" Theme.Side, "●")
        g.SetFont("s10 c" Theme.Text, Theme.FontSemi)
        this.Label := g.Add("Text", "x34 y8 w376 h20 Background" Theme.Side, "")
        this.G := g
    }

    ; Zeigt die Leiste, wenn etwas läuft und sie eingeschaltet ist
    static Show() {
        if (!Settings.Num("Overlay") || !(Macro.Running || Player.Running)) {
            this.Hide()
            return
        }
        if !IsObject(this.G)
            this.Create()
        x := (A_ScreenWidth - 420) // 2
        this.G.Show("x" x " y10 w420 h34 NoActivate")
        WinSetTransparent(225, "ahk_id " this.G.Hwnd)
    }

    static Hide() {
        if IsObject(this.G)
            this.G.Hide()
    }

    static Update(txt, color) {
        if !IsObject(this.G)
            return
        this.Label.Value := txt
        this.Dot.SetFont("c" color)
    }
}
