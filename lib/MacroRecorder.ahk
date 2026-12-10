; =====================================================================
;  MacroRecorder – nimmt Tasten und Mausklicks als neues Macro auf
;  Aufgenommen werden normale Spieltasten (siehe Codec.Allowed) und
;  Klicks im Roblox-Fenster. F-Tasten werden nie aufgenommen.
; =====================================================================
class MacroRecorder {
    static Active := false
    static Polling := false
    static Events := []
    static State := Map()
    static Keys := []
    static Mouse := true
    static T0 := 0
    static LastUi := 0
    static PollFn := 0

    static Toggle() {
        if this.Active
            this.Stop()
        else
            this.Start()
    }

    static Start() {
        if (this.Active || Macro.Running || Player.Running || Recorder.Active) {
            MainGui.Toast("Erst alles stoppen (F3)", "error")
            return
        }
        if !WinExist(Move.Window) {
            MainGui.Toast("Bitte zuerst Bee Swarm Simulator öffnen", "error")
            return
        }
        this.Active := true
        this.Polling := false
        this.Mouse := Settings.Num("RecMouse")
        this.BuildKeyList()
        MainGui.SetState("recording")
        PageRecord.Refresh()

        if Settings.Num("RecCountdown") {
            Loop 3 {
                if !this.Active
                    return
                PageRecord.SetLive("Aufnahme startet in " (4 - A_Index) " …", Theme.Yellow)
                MainGui.SetStatus("Aufnahme startet in " (4 - A_Index) " …")
                UI.Sound(800, 80)
                Sleep 920
            }
        }
        if !this.Active
            return
        try WinActivate(Move.Window)

        this.Events := []
        this.State := Map()
        for sc in this.Keys
            this.State[sc] := 0
        this.State["L"] := 0
        this.State["R"] := 0
        this.T0 := A_TickCount
        this.LastUi := 0
        if !IsObject(this.PollFn)
            this.PollFn := ObjBindMethod(this, "Poll")
        this.Polling := true
        SetTimer(this.PollFn, 10)
        UI.Sound(1200, 120)
        MainGui.SetStatus("● Aufnahme läuft – F4 zum Beenden")
        Logger.Add("Macro-Aufnahme gestartet")
    }

    ; Scancodes der Tasten, die aufgenommen werden (Tastatur-Layout egal)
    static BuildKeyList() {
        list := []
        seen := Map()
        for k in StrSplit("abcdefghijklmnopqrstuvwxyz0123456789") {
            sc := GetKeySC(k)
            if !sc
                continue
            name := Format("sc{:03X}", sc)
            if (!seen.Has(name) && Codec.Allowed(name)) {
                seen[name] := 1
                list.Push(name)
            }
        }
        for name in ["sc039", "sc02A", "sc01D", "sc00F", "sc01C", "sc001", "sc148", "sc150", "sc14B", "sc14D"] {
            if !seen.Has(name) {
                seen[name] := 1
                list.Push(name)
            }
        }
        this.Keys := list
    }

    static Poll() {
        now := A_TickCount - this.T0
        for sc in this.Keys {
            d := GetKeyState(sc, "P") ? 1 : 0
            if (d != this.State[sc]) {
                this.State[sc] := d
                this.Events.Push([now, "k", sc, d])
            }
        }
        if this.Mouse {
            for b in ["L", "R"] {
                d := GetKeyState(b = "L" ? "LButton" : "RButton", "P") ? 1 : 0
                if (d = this.State[b])
                    continue
                pos := this.MousePos()
                if (d && !IsObject(pos))        ; Klick außerhalb von Roblox ignorieren
                    continue
                this.State[b] := d
                if IsObject(pos)
                    this.Events.Push([now, "m", b, d, pos[1], pos[2]])
                else
                    this.Events.Push([now, "m", b, 0, 0.5, 0.5])
            }
        }
        if (now - this.LastUi >= 250) {
            this.LastUi := now
            PageRecord.SetLive("●  Aufnahme läuft  ·  " this.CountActions() " Aktionen  ·  " Round(now / 1000, 1) " s", Theme.Red)
        }
    }

    static CountActions() {
        n := 0
        for e in this.Events {
            if e[4]
                n += 1
        }
        return n
    }

    ; Mausposition relativ zum Roblox-Fenster (0..1), 0 = außerhalb
    static MousePos() {
        if !Move.RobloxActive()
            return 0
        try {
            MouseGetPos(&mx, &my)
            WinGetClientPos(&cx, &cy, &cw, &ch, Move.Window)
            if (cw <= 0 || ch <= 0)
                return 0
            fx := (mx - cx) / cw
            fy := (my - cy) / ch
            if (fx < 0 || fx > 1 || fy < 0 || fy > 1)
                return 0
            return [Round(fx, 4), Round(fy, 4)]
        }
        return 0
    }

    ; Aufnahme abbrechen ohne zu speichern
    static Cancel() {
        if !this.Active
            return
        this.Active := false
        this.Polling := false
        if IsObject(this.PollFn)
            SetTimer(this.PollFn, 0)
        MainGui.SetState("idle")
        MainGui.SetStatus("Aufnahme abgebrochen")
        PageRecord.Refresh()
    }

    static Stop() {
        if !this.Active
            return
        if !this.Polling {
            this.Cancel()
            return
        }
        this.Active := false
        this.Polling := false
        SetTimer(this.PollFn, 0)
        MainGui.SetState("idle")
        dur := A_TickCount - this.T0
        ; noch gedrückte Tasten loslassen
        for key, d in this.State {
            if !d
                continue
            if (key = "L" || key = "R")
                this.Events.Push([dur, "m", key, 0, 0.5, 0.5])
            else
                this.Events.Push([dur, "k", key, 0])
        }
        if (this.CountActions() = 0) {
            MainGui.SetStatus("Aufnahme leer – nichts gespeichert")
            MainGui.Toast("Aufnahme war leer", "error")
            PageRecord.Refresh()
            return
        }
        UI.Sound(1500, 150)
        try WinActivate("ahk_id " MainGui.G.Hwnd)
        MainGui.OwnDialogs()
        ib := InputBox("Wie soll das Macro heißen?", "Macro speichern", "w340 h130", "Mein Macro " FormatTime(, "HH.mm"))
        if (ib.Result != "OK") {
            MainGui.SetStatus("Aufnahme verworfen")
            PageRecord.Refresh()
            return
        }
        name := Trim(ib.Value)
        if (name = "")
            name := "Mein Macro"
        m := {name: SubStr(name, 1, 40)
            , desc: "Selbst aufgenommen am " FormatTime(, "dd.MM.yyyy") " um " FormatTime(, "HH:mm") " Uhr."
            , events: this.Events, builtin: false, file: ""}
        Library.Add(m)
        Logger.Add("Macro gespeichert: " m.name " (" Library.Summary(m) ")")
        MainGui.SetStatus("„" m.name "“ gespeichert")
        MainGui.Toast("„" m.name "“ ist jetzt in der Bibliothek", "ok")
        PageRecord.Refresh()
        PageLibrary.ShowSelected()
        MainGui.ShowPage("Bibliothek")
    }
}
