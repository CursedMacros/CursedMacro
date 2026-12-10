; =====================================================================
;  Theme – Farben und Schriften
; =====================================================================
class Theme {
    static BG          := "0F1116"   ; Fensterhintergrund
    static Side        := "13161D"   ; Seitenleiste
    static SideHover   := "1C2029"
    static SideActive  := "232838"
    static Card        := "181B23"   ; Karten
    static Field       := "222632"   ; Felder, Kacheln, Buttons
    static FieldHover  := "2C3140"
    static Selected    := "2A2540"
    static Line        := "262A35"
    static Text        := "ECEEF3"
    static Muted       := "8A92A6"
    static Dim         := "5D6478"
    static Accent      := "9B6BFF"   ; wird durch die gewählte Akzentfarbe ersetzt
    static AccentHover := "AF8AFF"
    static AccentText  := "FFFFFF"
    static Green       := "2FBF71"
    static GreenHover  := "40D383"
    static GreenText   := "07170E"
    static Red         := "E5484D"
    static RedHover    := "F25E62"
    static Yellow      := "F5B51B"
    static Off         := "343947"
    static Font        := "Segoe UI"
    static FontSemi    := "Segoe UI Semibold"
    static FontSymbol  := "Segoe UI Symbol"
    static FontIcons   := "Segoe MDL2 Assets"
    static FontMono    := "Consolas"

    static AccentNames := ["Lila", "Honig", "Blau", "Grün", "Rot"]
    static Presets := Map(
        "Lila",  ["9B6BFF", "AF8AFF", "FFFFFF"],
        "Honig", ["F5B51B", "FFC93D", "1A1300"],
        "Blau",  ["3D8BFF", "5C9FFF", "FFFFFF"],
        "Grün",  ["2FBF71", "40D383", "07170E"],
        "Rot",   ["E5484D", "F25E62", "FFFFFF"]
    )

    static ApplyAccent(name) {
        if !this.Presets.Has(name)
            return
        p := this.Presets[name]
        this.Accent := p[1]
        this.AccentHover := p[2]
        this.AccentText := p[3]
    }
}
