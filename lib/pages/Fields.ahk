; =====================================================================
;  Seite: Felder & Wege
; =====================================================================
class PageFields {
    static Rows := []

    static Build() {
        x := MainGui.CX
        w := MainGui.CW
        MainGui.BeginPage("Felder", "Felder & Wege", "Nimm bis zu 5 Wege vom Hive zu deinen Feldern auf")

        MainGui.Card(x, 80, w, 300, "Deine Felder")
        Loop 5
            this.Row(A_Index, 48 + (A_Index - 1) * 48)

        MainGui.Card(x, 394, w, 206, "Feld-Rotation")
        UI.Toggle(18, 50, "Rotate", "Jede Runde zum nächsten aufgenommenen Feld wechseln", w - 36 - 66)
        UI.Text("x18 y96 w" (w - 36) " h90", "So nimmst du einen Weg auf: Bei einem Feld auf „Aufnehmen“ klicken. Dein Charakter wird zurückgesetzt und spawnt am Hive. Nach dem Piepton läufst du selbst zum Feld und drückst dort F4.`n`nWichtig: Während der Aufnahme die Kamera nicht drehen.", Theme.Muted, 9)
    }

    static Row(i, y) {
        r := {}
        selFn := (*) => PageFields.Select(i)
        r.sel := UI.Text("x18 y" y " w38 h40 Center +0x200 +0x100", "○", Theme.Muted, 13, Theme.FontSymbol, Theme.Field)
        r.sel.OnEvent("Click", selFn)
        r.name := UI.Text("x60 y" y " w200 h40 +0x200 +0x100", "", Theme.Text, 10, Theme.FontSemi, Theme.Field)
        r.name.OnEvent("Click", selFn)
        r.status := UI.Text("x264 y" y " w120 h40 +0x200", "", Theme.Muted, 9, Theme.FontSymbol, Theme.Field)
        r.rec := UI.Button(388, y, 104, 40, "Aufnehmen", (*) => Recorder.Toggle(i), "normal", 9)
        UI.Button(496, y, 86, 40, "Name", (*) => PageFields.Rename(i), "normal", 9)
        UI.Button(586, y, 86, 40, "Löschen", (*) => PageFields.Delete(i), "normal", 9)
        this.Rows.Push(r)
    }

    static Refresh() {
        active := Integer(Settings.Num("ActiveProfile"))
        for i, r in this.Rows {
            isActive := (i = active)
            r.sel.Value := isActive ? "●" : "○"
            r.sel.SetFont("c" (isActive ? Theme.Accent : Theme.Muted))
            r.name.Value := "  " Settings.ProfileName(i)
            sec := Recorder.Duration(Settings.ProfilePath(i))
            r.status.Value := (sec > 0) ? "  ✔  " sec " s" : "  –  leer"
            r.status.SetFont("c" (sec > 0 ? Theme.Green : Theme.Muted))
            recording := (Recorder.Active && Recorder.Target = i)
            r.rec.Value := recording ? "Stopp (F4)" : (sec > 0 ? "Neu aufnehmen" : "Aufnehmen")
            UI.SetKind(r.rec, recording ? "red" : (sec > 0 ? "normal" : "accent"))
        }
        PageDashboard.UpdateSub()
    }

    static Select(i) {
        Settings.Set("ActiveProfile", i)
        this.Refresh()
    }

    static Rename(i) {
        MainGui.OwnDialogs()
        ib := InputBox("Neuer Name für „" Settings.ProfileName(i) "“:", "Feld umbenennen", "w320 h130", Settings.ProfileName(i))
        if (ib.Result != "OK")
            return
        name := Trim(ib.Value)
        if (name = "")
            return
        Settings.Set("Profile" i "Name", SubStr(name, 1, 24))
        this.Refresh()
    }

    static Delete(i) {
        if (Settings.ProfilePath(i) = "") {
            MainGui.Toast("Dieses Feld hat noch keinen Weg")
            return
        }
        MainGui.OwnDialogs()
        if (MsgBox("Weg zu „" Settings.ProfileName(i) "“ wirklich löschen?", "Weg löschen", "YesNo Icon!") != "Yes")
            return
        Settings.Set("Profile" i "Path", "")
        Logger.Add("Weg gelöscht: " Settings.ProfileName(i))
        MainGui.Toast("Weg gelöscht")
        this.Refresh()
    }
}
