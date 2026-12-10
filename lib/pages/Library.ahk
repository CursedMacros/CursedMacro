; =====================================================================
;  Seite: Macro-Bibliothek
;  Links die Liste (mit Seiten), rechts die Details des gewählten Macros
; =====================================================================
class PageLibrary {
    static Rows := []
    static PerPage := 8
    static Page := 1
    static C := Map()
    static ListW := 404

    static Build() {
        x := MainGui.CX
        lw := this.ListW
        MainGui.BeginPage("Bibliothek", "Macro-Bibliothek", "Vorgefertigte und eigene Macros – auswählen und abspielen")

        ; --- Liste ---
        MainGui.Card(x, 80, lw, 520, "Macros")
        this.C["Count"] := UI.Text("x" (lw - 158) " y14 w140 h22 Right +0x200", "", Theme.Muted, 9)
        Loop this.PerPage
            this.Row(A_Index, 48 + (A_Index - 1) * 54)
        UI.Button(18, 474, 34, 30, "‹", (*) => PageLibrary.Turn(-1))
        this.C["PageLbl"] := UI.Text("x56 y474 w" (lw - 112) " h30 Center +0x200", "", Theme.Muted, 9, Theme.Font, Theme.Field)
        UI.Button(lw - 52, 474, 34, 30, "›", (*) => PageLibrary.Turn(1))

        ; --- Details ---
        dx := x + lw + 14
        dw := MainGui.CW - lw - 14
        iw := dw - 36
        MainGui.Card(dx, 80, dw, 520, "Details")
        this.C["Name"] := UI.Text("x18 y46 w" iw " h46", "", Theme.Text, 12, Theme.FontSemi)
        this.C["Type"] := UI.Text("x18 y94 w" iw " h20", "", Theme.Accent, 9, Theme.FontSemi)
        this.C["Desc"] := UI.Text("x18 y118 w" iw " h70", "", Theme.Muted, 9)
        this.C["Info"] := UI.Text("x18 y192 w" iw " h20", "", Theme.Text, 9)
        UI.Text("x18 y222 w" iw " h22 +0x200", "Wiederholen", Theme.Muted, 9)
        UI.Stepper(18, 246, "PlayLoops", 1, 0, 999, "x", "Endlos")
        UI.Text("x18 y284 w" iw " h22 +0x200", "Tempo", Theme.Muted, 9)
        UI.Stepper(18, 308, "PlaySpeed", 25, 25, 300, "%")
        this.C["Play"] := UI.Button(18, 354, iw, 40, "Abspielen  (F5)", (*) => PageLibrary.PlaySelected(), "accent", 11)
        hw := (iw - 8) // 2
        UI.Button(18, 402, hw, 34, "Code kopieren", (*) => PageLibrary.CopyCode(), "normal", 9)
        UI.Button(26 + hw, 402, hw, 34, "Duplizieren", (*) => PageLibrary.Duplicate(), "normal", 9)
        this.C["Rename"] := UI.Button(18, 444, hw, 34, "Umbenennen", (*) => PageLibrary.Rename(), "normal", 9)
        this.C["Delete"] := UI.Button(26 + hw, 444, hw, 34, "Löschen", (*) => PageLibrary.Delete(), "normal", 9)
        UI.Text("x18 y486 w" iw " h20", "Tipp: F5 startet und stoppt das gewählte Macro", Theme.Dim, 8)
    }

    static Row(i, y) {
        lw := this.ListW
        r := {}
        fn := (*) => PageLibrary.SelectRow(i)
        r.name := UI.Text("x18 y" y " w" (lw - 36 - 84) " h26 +0x200 +0x100", "", Theme.Text, 10, Theme.FontSemi, Theme.Field)
        r.sub := UI.Text("x18 y" (y + 26) " w" (lw - 36 - 84) " h22 +0x100", "", Theme.Muted, 8, Theme.Font, Theme.Field)
        r.name.OnEvent("Click", fn)
        r.sub.OnEvent("Click", fn)
        r.entry := UI.Register([r.name, r.sub], Theme.Field, Theme.FieldHover, [Theme.Text, Theme.Muted])
        r.play := UI.Button(lw - 18 - 78, y, 78, 48, "Play", (*) => PageLibrary.PlayRow(i), "normal", 9)
        this.Rows.Push(r)
    }

    ; Index in der Bibliothek für Zeile i der aktuellen Seite
    static IndexOf(i) {
        return (this.Page - 1) * this.PerPage + i
    }

    static Pages() {
        return Max(1, Ceil(Library.Count() / this.PerPage))
    }

    static Refresh() {
        if (this.Rows.Length = 0)
            return
        this.Page := Max(1, Min(this.Page, this.Pages()))
        own := 0
        for m in Library.Items {
            if !m.builtin
                own += 1
        }
        this.C["Count"].Value := Library.Count() " Macros  ·  " own " eigene"
        this.C["PageLbl"].Value := "Seite " this.Page " / " this.Pages()

        for i, r in this.Rows {
            idx := this.IndexOf(i)
            m := Library.Get(idx)
            vis := IsObject(m)
            r.name.Visible := vis
            r.sub.Visible := vis
            r.play.Visible := vis
            if !vis
                continue
            sel := (idx = Library.Selected)
            playing := Player.IsPlaying(m)
            r.name.Value := "  " m.name
            r.sub.Value := "   " (m.builtin ? "Vorgefertigt" : "Eigenes") "  ·  " Library.Summary(m)
            r.entry.bg := sel ? Theme.Selected : Theme.Field
            r.entry.hover := sel ? Theme.Selected : Theme.FieldHover
            r.entry.fg := [sel ? Theme.Accent : Theme.Text, Theme.Muted]
            UI.Repaint(r.entry)
            r.play.Value := playing ? "Stopp" : "Play"
            UI.SetKind(r.play, playing ? "red" : (sel ? "accent" : "normal"))
        }
        this.RefreshDetails()
    }

    static RefreshDetails() {
        m := Library.Current()
        if !IsObject(m) {
            this.C["Name"].Value := "Kein Macro ausgewählt"
            this.C["Type"].Value := ""
            this.C["Desc"].Value := ""
            this.C["Info"].Value := ""
            return
        }
        this.C["Name"].Value := m.name
        this.C["Type"].Value := m.builtin ? "VORGEFERTIGT" : "EIGENES MACRO"
        this.C["Desc"].Value := m.desc
        this.C["Info"].Value := "⏱  " Library.Summary(m)
        playing := Player.IsPlaying(m)
        this.C["Play"].Value := playing ? "Stoppen  (F5)" : "Abspielen  (F5)"
        UI.SetKind(this.C["Play"], playing ? "red" : "accent")
        UI.SetKind(this.C["Rename"], "normal")
        UI.SetKind(this.C["Delete"], m.builtin ? "normal" : "red")
    }

    static SelectRow(i) {
        idx := this.IndexOf(i)
        if !IsObject(Library.Get(idx))
            return
        Library.Selected := idx
        this.Refresh()
    }

    static Turn(dir) {
        this.Page := Max(1, Min(this.Page + dir, this.Pages()))
        this.Refresh()
    }

    static PlayRow(i) {
        idx := this.IndexOf(i)
        m := Library.Get(idx)
        if !IsObject(m)
            return
        Library.Selected := idx
        if Player.IsPlaying(m) {
            Player.Stop("Abspielen gestoppt")
            return
        }
        if Player.Running
            Player.Stop("Abspielen gestoppt")
        Player.Play(m)
        this.Refresh()
    }

    static PlaySelected() {
        Player.Toggle()
        this.Refresh()
    }

    static CopyCode() {
        m := Library.Current()
        if !IsObject(m)
            return
        code := Codec.ToCode(m)
        A_Clipboard := code
        MainGui.Toast("Code kopiert (" StrLen(code) " Zeichen) – jetzt verschicken!", "ok")
        Logger.Add("Code kopiert: " m.name)
    }

    static Duplicate() {
        if Library.Duplicate(Library.Selected) {
            this.Page := this.Pages()
            MainGui.Toast("Kopie gespeichert – jetzt kannst du sie umbenennen", "ok")
            this.Refresh()
        }
    }

    static Rename() {
        m := Library.Current()
        if !IsObject(m)
            return
        if m.builtin {
            MainGui.Toast("Vorgefertigte Macros erst duplizieren", "error")
            return
        }
        MainGui.OwnDialogs()
        ib := InputBox("Neuer Name:", "Macro umbenennen", "w320 h130", m.name)
        if (ib.Result != "OK" || Trim(ib.Value) = "")
            return
        Library.Rename(Library.Selected, Trim(ib.Value))
        MainGui.Toast("Umbenannt", "ok")
        this.Refresh()
    }

    static Delete() {
        m := Library.Current()
        if !IsObject(m)
            return
        if m.builtin {
            MainGui.Toast("Vorgefertigte Macros kann man nicht löschen", "error")
            return
        }
        if Player.IsPlaying(m)
            Player.Stop("Abspielen gestoppt")
        MainGui.OwnDialogs()
        if (MsgBox("„" m.name "“ wirklich löschen?", "Macro löschen", "YesNo Icon!") != "Yes")
            return
        Library.Delete(Library.Selected)
        Logger.Add("Macro gelöscht: " m.name)
        MainGui.Toast("Gelöscht")
        this.Refresh()
    }

    ; neu hinzugefügtes Macro anzeigen
    static ShowSelected() {
        this.Page := Ceil(Library.Selected / this.PerPage)
        this.Refresh()
    }
}
