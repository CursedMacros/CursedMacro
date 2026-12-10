; =====================================================================
;  UI – Bausteine für das Menü (Text, Buttons, Schalter, Regler, Auswahl)
;  Alle Elemente sind Text-Controls mit eigener Hintergrundfarbe.
;  Sie überlappen sich nie, dadurch gibt es keine Zeichenfehler.
; =====================================================================
class UI {
    static G := 0               ; Fenster, in das gerade gebaut wird
    static Bg := "000000"       ; dessen Hintergrundfarbe
    static Hover := Map()       ; hwnd -> Eintrag
    static HoverEntry := 0
    static HoverId := 0
    static NextId := 0
    static Bound := Map()       ; Einstellungs-Key -> Anzeige
    static Started := false

    static Init() {
        if this.Started
            return
        this.Started := true
        OnMessage(0x0200, ObjBindMethod(this, "OnMouseMove"))
        SetTimer(ObjBindMethod(this, "CheckLeave"), 150)
    }

    static Target(g, bg) {
        this.G := g
        this.Bg := bg
    }

    static Sound(freq, dur) {
        if Settings.Num("Sounds")
            SoundBeep(freq, dur)
    }

    ; ---------------- Grundbaustein ----------------
    static Text(opts, txt, color := "", size := 10, font := "", bg := "") {
        g := this.G
        g.SetFont("s" size " norm c" (color != "" ? color : Theme.Text), font != "" ? font : Theme.Font)
        return g.Add("Text", opts " Background" (bg != "" ? bg : this.Bg), txt)
    }

    ; ---------------- Hover ----------------
    ; fg darf eine Farbe oder ein Array (eine Farbe je Control) sein
    static Register(ctrls, bg, hover, fg) {
        this.NextId += 1
        entry := {id: this.NextId, ctrls: ctrls, bg: bg, hover: hover, fg: fg}
        for c in ctrls
            this.Hover[c.Hwnd] := entry
        return entry
    }

    static Paint(entry, bg) {
        for i, c in entry.ctrls {
            col := (entry.fg is Array) ? entry.fg[i] : entry.fg
            c.Opt("+Background" bg)
            c.SetFont("c" col)
            c.Redraw()
        }
    }

    static Repaint(entry) {
        this.Paint(entry, entry.id = this.HoverId ? entry.hover : entry.bg)
    }

    static OnMouseMove(wParam, lParam, msg, hwnd) {
        entry := this.Hover.Has(hwnd) ? this.Hover[hwnd] : 0
        id := IsObject(entry) ? entry.id : 0
        if (id = this.HoverId)
            return
        if (this.HoverId != 0)
            this.Paint(this.HoverEntry, this.HoverEntry.bg)
        this.HoverId := id
        this.HoverEntry := entry
        if (id != 0)
            this.Paint(entry, entry.hover)
    }

    ; Maus hat das Fenster verlassen -> Hover zurücksetzen
    static CheckLeave() {
        if (this.HoverId = 0)
            return
        MouseGetPos(, , , &hwnd, 2)
        if (!this.Hover.Has(hwnd) || this.Hover[hwnd].id != this.HoverId) {
            this.Paint(this.HoverEntry, this.HoverEntry.bg)
            this.HoverId := 0
            this.HoverEntry := 0
        }
    }

    ; ---------------- Buttons ----------------
    static Colors(kind) {
        switch kind {
            case "accent":
                return [Theme.Accent, Theme.AccentHover, Theme.AccentText]
            case "green":
                return [Theme.Green, Theme.GreenHover, Theme.GreenText]
            case "red":
                return [Theme.Red, Theme.RedHover, "FFFFFF"]
            default:
                return [Theme.Field, Theme.FieldHover, Theme.Text]
        }
    }

    static Button(x, y, w, h, txt, fn, kind := "normal", size := 10) {
        col := this.Colors(kind)
        c := this.Text("x" x " y" y " w" w " h" h " Center +0x200 +0x100", txt, col[3], size, Theme.FontSemi, col[1])
        c.OnEvent("Click", fn)
        c.OnEvent("DoubleClick", fn)
        this.Register([c], col[1], col[2], col[3])
        return c
    }

    ; Farbe eines Buttons ändern (z. B. Abspielen -> Stopp)
    static SetKind(ctrl, kind) {
        if !this.Hover.Has(ctrl.Hwnd)
            return
        col := this.Colors(kind)
        entry := this.Hover[ctrl.Hwnd]
        entry.bg := col[1]
        entry.hover := col[2]
        entry.fg := col[3]
        this.Repaint(entry)
    }

    static Label(x, y, w, txt) {
        return this.Text("x" x " y" y " w" w " h30 +0x200", txt, Theme.Text, 10)
    }

    ; ---------------- Schalter AN/AUS ----------------
    static Toggle(x, y, key, label, labelW) {
        lbl := this.Text("x" x " y" y " w" labelW " h30 +0x200 +0x100", label, Theme.Text, 10)
        sw := this.Text("x" (x + labelW + 10) " y" y " w56 h30 Center +0x200 +0x100", "", Theme.Text, 9, Theme.FontSemi, Theme.Off)
        fn := (*) => UI.Flip(key)
        sw.OnEvent("Click", fn)
        sw.OnEvent("DoubleClick", fn)
        lbl.OnEvent("Click", fn)
        this.Bound[key] := {sw: sw, entry: this.Register([sw], Theme.Off, Theme.FieldHover, Theme.Muted)}
        this.PaintToggle(key)
        return sw
    }

    static Flip(key) {
        Settings.Set(key, Settings.Num(key) ? 0 : 1)
        this.PaintToggle(key)
        MainGui.OnSettingChanged(key)
    }

    static PaintToggle(key) {
        b := this.Bound[key]
        on := Settings.Num(key)
        b.sw.Value := on ? "AN" : "AUS"
        b.entry.bg := on ? Theme.Green : Theme.Off
        b.entry.hover := on ? Theme.GreenHover : Theme.FieldHover
        b.entry.fg := on ? Theme.GreenText : Theme.Muted
        this.Repaint(b.entry)
    }

    ; ---------------- Zahlen-Regler  [−] 120 s [+] ----------------
    static Stepper(x, y, key, step, minV, maxV, suffix := "", zeroText := "") {
        this.Button(x, y, 30, 30, "−", (*) => UI.Step(key, -step, minV, maxV))
        lbl := this.Text("x" (x + 34) " y" y " w90 h30 Center +0x200", "", Theme.Text, 10, Theme.FontSemi, Theme.Field)
        this.Button(x + 128, y, 30, 30, "+", (*) => UI.Step(key, step, minV, maxV))
        this.Bound[key] := {lbl: lbl, suffix: suffix, zeroText: zeroText}
        this.ShowValue(key)
        return lbl
    }

    static Step(key, delta, minV, maxV) {
        v := Settings.Num(key) + delta
        v := Max(minV, Min(maxV, v))
        Settings.Set(key, Integer(v))
        this.ShowValue(key)
        MainGui.OnSettingChanged(key)
    }

    static ShowValue(key) {
        b := this.Bound[key]
        v := Integer(Settings.Num(key))
        b.lbl.Value := (v = 0 && b.zeroText != "") ? b.zeroText : (v (b.suffix != "" ? " " b.suffix : ""))
    }

    ; ---------------- Auswahl  [‹] Zickzack [›] ----------------
    static Selector(x, y, key, items, w := 150) {
        this.Button(x, y, 30, 30, "‹", (*) => UI.Cycle(key, items, -1))
        lbl := this.Text("x" (x + 34) " y" y " w" w " h30 Center +0x200", "", Theme.Text, 10, Theme.FontSemi, Theme.Field)
        this.Button(x + 38 + w, y, 30, 30, "›", (*) => UI.Cycle(key, items, 1))
        this.Bound[key] := {lbl: lbl}
        lbl.Value := Settings.Get(key)
        return lbl
    }

    static Cycle(key, items, dir) {
        cur := String(Settings.Get(key))
        idx := 1
        for i, v in items {
            if (String(v) = cur)
                idx := i
        }
        idx := Mod(idx - 1 + dir + items.Length, items.Length) + 1
        Settings.Set(key, items[idx])
        this.Bound[key].lbl.Value := items[idx]
        MainGui.OnSettingChanged(key)
    }
}
