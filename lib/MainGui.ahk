; =====================================================================
;  MainGui – Hauptfenster, Seitenleiste, Karten, Meldungen
;  Die einzelnen Seiten liegen in lib\pages\.
; =====================================================================
class MainGui {
    static G := 0
    static Side := 0
    static Version := "3.0.0"
    static W := 940
    static H := 620
    static SideW := 210
    static CX := 230           ; Inhaltsbereich: x
    static CW := 690           ; Inhaltsbereich: Breite
    static Pages := Map()      ; Name -> {cards, ctrls}
    static Building := ""
    static CurPage := ""
    static Nav := Map()
    static State := "idle"
    static ToastGui := 0
    static ToastText := 0
    static ToastFn := 0

    static Build() {
        Theme.ApplyAccent(Settings.Get("AccentName"))
        g := Gui("-MaximizeBox" (Settings.Num("AlwaysOnTop") ? " +AlwaysOnTop" : ""), "CursedMacro")
        this.G := g
        g.BackColor := Theme.BG
        g.MarginX := 0
        g.MarginY := 0
        g.OnEvent("Close", (*) => ExitApp())
        UI.Init()
        ; dunkle Titelleiste (Windows 10/11)
        try DllCall("dwmapi\DwmSetWindowAttribute", "ptr", g.Hwnd, "int", 20, "int*", 1, "int", 4)

        this.BuildSidebar()
        PageDashboard.Build()
        PageFields.Build()
        PageGather.Build()
        PageHotbar.Build()
        PageLibrary.Build()
        PageRecord.Build()
        PageCodes.Build()
        PageSettings.Build()
        PageDiscord.Build()
        PageLog.Build()
        PageInfo.Build()
        this.BuildToast()

        this.ShowPage("Dashboard")
        this.SetState("idle")
        this.RefreshLog()
        this.Tick()
        SetTimer(ObjBindMethod(this, "Tick"), 1000)
        g.Show("w" this.W " h" this.H)
    }

    ; ================================================================
    ;  Seitenleiste
    ; ================================================================
    static BuildSidebar() {
        s := Gui("-Caption +Parent" this.G.Hwnd)
        s.BackColor := Theme.Side
        s.MarginX := 0
        s.MarginY := 0
        this.Side := s
        UI.Target(s, Theme.Side)
        sw := this.SideW

        UI.Text("x22 y18 w" (sw - 30) " h32 +0x200", "CursedMacro", Theme.Accent, 16, Theme.FontSemi)
        UI.Text("x22 y50 w" (sw - 30) " h18", "v" this.Version "  ·  Bee Swarm Simulator", Theme.Dim, 8)

        groups := [
            ["FARMEN", [["Dashboard", 0xE80F], ["Felder", 0xE707], ["Sammeln", 0xE895], ["Hotbar", 0xE765]]],
            ["MACROS", [["Bibliothek", 0xE8F1], ["Aufnehmen", 0xE7C8], ["Codes", 0xE72D]]],
            ["SYSTEM", [["Einstellungen", 0xE713], ["Discord", 0xE8BD], ["Protokoll", 0xE8FD], ["Info", 0xE946]]]
        ]
        y := 84
        for grp in groups {
            UI.Text("x22 y" y " w" (sw - 30) " h20 +0x200", grp[1], Theme.Dim, 8, Theme.FontSemi)
            y += 22
            for it in grp[2] {
                this.NavItem(it[1], it[2], y)
                y += 36
            }
            y += 8
        }
        UI.Text("x22 y" (this.H - 34) " w" (sw - 30) " h20 +0x200", "F1 Farmen  ·  F3 Stop  ·  F5 Play", Theme.Dim, 8)
        s.Show("x0 y0 w" sw " h" this.H " NoActivate")
    }

    static NavItem(name, icon, y) {
        sw := this.SideW
        strip := UI.Text("x0 y" y " w3 h36", "", Theme.Side, 10, "", Theme.Side)
        ic := UI.Text("x3 y" y " w45 h36 Center +0x200 +0x100", Chr(icon), Theme.Muted, 11, Theme.FontIcons)
        lb := UI.Text("x48 y" y " w" (sw - 48) " h36 +0x200 +0x100", name, Theme.Muted, 10, Theme.FontSemi)
        fn := (*) => MainGui.ShowPage(name)
        ic.OnEvent("Click", fn)
        lb.OnEvent("Click", fn)
        entry := UI.Register([ic, lb], Theme.Side, Theme.SideHover, Theme.Muted)
        this.Nav[name] := {strip: strip, entry: entry}
    }

    ; ================================================================
    ;  Seiten und Karten
    ; ================================================================
    static BeginPage(name, title, subtitle) {
        this.Building := name
        this.Pages[name] := {cards: [], ctrls: []}
        UI.Target(this.G, Theme.BG)
        p := this.Pages[name]
        p.ctrls.Push(UI.Text("x" this.CX " y18 w" (this.CW - 340) " h34 +0x200", title, Theme.Text, 18, Theme.FontSemi))
        p.ctrls.Push(UI.Text("x" this.CX " y52 w" (this.CW - 340) " h20", subtitle, Theme.Muted, 9))
    }

    ; Karte = eigenes Kindfenster mit runden Ecken. Danach wird in die Karte gebaut.
    static Card(x, y, w, h, title := "") {
        c := Gui("-Caption +Parent" this.G.Hwnd)
        c.BackColor := Theme.Card
        c.MarginX := 0
        c.MarginY := 0
        this.Pages[this.Building].cards.Push({g: c, x: x, y: y, w: w, h: h, round: false})
        UI.Target(c, Theme.Card)
        if (title != "")
            UI.Text("x18 y14 w" (w - 36) " h22 +0x200", title, Theme.Text, 11, Theme.FontSemi)
        return c
    }

    static RoundCorners(g, w, h, r) {
        s := A_ScreenDPI / 96
        try WinSetRegion("0-0 w" Round(w * s) " h" Round(h * s) " R" Round(r * s) "-" Round(r * s), "ahk_id " g.Hwnd)
    }

    static ShowPage(name) {
        if !this.Pages.Has(name)
            return
        for n, p in this.Pages {
            if (n = name)
                continue
            for c in p.ctrls
                c.Visible := false
            for card in p.cards
                card.g.Hide()
        }
        p := this.Pages[name]
        for c in p.ctrls
            c.Visible := true
        for card in p.cards {
            card.g.Show("x" card.x " y" card.y " w" card.w " h" card.h " NoActivate")
            if !card.round {
                this.RoundCorners(card.g, card.w, card.h, 14)
                card.round := true
            }
        }
        for n, nav in this.Nav {
            active := (n = name)
            nav.entry.bg := active ? Theme.SideActive : Theme.Side
            nav.entry.hover := active ? Theme.SideActive : Theme.SideHover
            nav.entry.fg := active ? Theme.Text : Theme.Muted
            nav.strip.Opt("+Background" (active ? Theme.Accent : Theme.Side))
            nav.strip.Redraw()
            UI.Repaint(nav.entry)
        }
        this.CurPage := name
        switch name {
            case "Felder":
                PageFields.Refresh()
            case "Bibliothek":
                PageLibrary.Refresh()
            case "Codes":
                PageCodes.Refresh()
            case "Aufnehmen":
                PageRecord.Refresh()
        }
    }

    ; ================================================================
    ;  Kleine Meldung oben rechts
    ; ================================================================
    static BuildToast() {
        t := Gui("-Caption +Parent" this.G.Hwnd)
        t.BackColor := Theme.Field
        t.MarginX := 0
        t.MarginY := 0
        UI.Target(t, Theme.Field)
        this.ToastText := UI.Text("x14 y0 w302 h40 +0x200", "", Theme.Text, 9, Theme.FontSemi)
        this.ToastGui := t
    }

    ; kind: info | ok | error
    static Toast(msg, kind := "info") {
        if !IsObject(this.ToastGui)
            return
        bg := (kind = "ok") ? Theme.Green : (kind = "error") ? Theme.Red : Theme.Field
        fg := (kind = "ok") ? Theme.GreenText : (kind = "error") ? "FFFFFF" : Theme.Text
        this.ToastGui.BackColor := bg
        this.ToastText.Opt("+Background" bg)
        this.ToastText.SetFont("c" fg)
        this.ToastText.Value := msg
        this.ToastGui.Show("x" (this.CX + this.CW - 320) " y24 w320 h40 NoActivate")
        this.RoundCorners(this.ToastGui, 320, 40, 12)
        if !IsObject(this.ToastFn)
            this.ToastFn := ObjBindMethod(this, "HideToast")
        SetTimer(this.ToastFn, -2800)
    }

    static HideToast() {
        if IsObject(this.ToastGui)
            this.ToastGui.Hide()
    }

    ; ================================================================
    ;  Status, Zustand, Statistik
    ; ================================================================
    static SetStatus(txt) {
        PageDashboard.SetStatus(txt)
        Overlay.Update(txt, this.StateColor())
    }

    static StateColor() {
        switch this.State {
            case "running":
                return Theme.Green
            case "paused":
                return Theme.Yellow
            case "recording":
                return Theme.Red
            case "playing":
                return Theme.Accent
            default:
                return Theme.Muted
        }
    }

    ; idle | running | paused | recording | playing
    static SetState(state) {
        this.State := state
        PageDashboard.SetState(state, this.StateColor())
        Overlay.Update(PageDashboard.StatusText(), this.StateColor())
    }

    static OnSettingChanged(key) {
        switch key {
            case "AlwaysOnTop":
                this.G.Opt(Settings.Num("AlwaysOnTop") ? "+AlwaysOnTop" : "-AlwaysOnTop")
            case "Overlay":
                Overlay.Show()
            case "ActiveProfile", "Rotate":
                PageFields.Refresh()
            case "AccentName":
                PageSettings.AccentChanged()
        }
    }

    static RefreshLog() {
        PageDashboard.RefreshLog()
        PageLog.Refresh()
    }

    static Tick() {
        PageDashboard.Tick()
    }

    static Duration(ms) {
        s := Floor(ms / 1000)
        return Format("{:02}:{:02}:{:02}", s // 3600, Mod(s, 3600) // 60, Mod(s, 60))
    }

    static Indent(txt) {
        return (txt = "") ? "" : " " StrReplace(txt, "`n", "`n ")
    }

    ; Dialoge (InputBox/MsgBox) gehören zum Hauptfenster
    static OwnDialogs() {
        this.G.Opt("+OwnDialogs")
    }
}
