; =====================================================================
;  Player – spielt Macros aus der Bibliothek ab
;  Stoppt sofort, wenn Roblox nicht mehr im Vordergrund ist,
;  damit nie in andere Programme getippt wird.
; =====================================================================
class Player {
    static Running := false
    static Current := 0
    static RunFn := 0
    static Held := Map()

    ; Läuft gerade genau dieses Macro?
    static IsPlaying(m) {
        return this.Running && IsObject(this.Current) && IsObject(m) && ObjPtr(this.Current) = ObjPtr(m)
    }

    static Toggle(m := 0) {
        if this.Running {
            this.Stop("Abspielen gestoppt")
            return
        }
        this.Play(IsObject(m) ? m : Library.Current())
    }

    static Play(m) {
        if !IsObject(m)
            return
        if this.Running
            return
        if (Macro.Running || Recorder.Active || MacroRecorder.Active) {
            MainGui.Toast("Erst Farmen / Aufnahme stoppen", "error")
            return
        }
        if (m.events.Length = 0) {
            MainGui.Toast("Dieses Macro ist leer", "error")
            return
        }
        if !Move.Focus() {
            MainGui.Toast("Roblox nicht gefunden", "error")
            return
        }
        this.Current := m
        this.Running := true
        this.Held := Map()
        MainGui.SetState("playing")
        Logger.Add("Abspielen: " m.name)
        Overlay.Show()
        PageLibrary.Refresh()
        if !IsObject(this.RunFn)
            this.RunFn := ObjBindMethod(this, "Run")
        SetTimer(this.RunFn, -1)
    }

    static Run() {
        m := this.Current
        loops := Integer(Settings.Num("PlayLoops"))          ; 0 = endlos
        speed := Max(Settings.Num("PlaySpeed"), 10) / 100
        n := 0
        while (this.Running && (loops = 0 || n < loops)) {
            n += 1
            MainGui.SetStatus("Spiele „" m.name "“ – Durchgang " n (loops ? " / " loops : " (endlos)"))
            if !this.PlayOnce(m.events, speed)
                return
            this.ReleaseAll()
        }
        if this.Running
            this.Stop("Fertig: „" m.name "“")
    }

    static PlayOnce(events, speed) {
        t0 := A_TickCount
        for e in events {
            target := e[1] / speed
            while (A_TickCount - t0 < target) {
                if !this.Running {
                    this.ReleaseAll()
                    return false
                }
                Sleep 5
            }
            if !this.Running {
                this.ReleaseAll()
                return false
            }
            if !Move.RobloxActive() {
                this.Stop("Gestoppt – Roblox ist nicht mehr im Vordergrund")
                return false
            }
            this.Exec(e)
        }
        return true
    }

    static Exec(e) {
        if (e[2] = "k") {
            Send("{" e[3] (e[4] ? " down}" : " up}"))
            this.Track(e[3], e[4])
            return
        }
        btn := (e[3] = "R") ? "Right" : "Left"
        try {
            WinGetClientPos(&cx, &cy, &cw, &ch, Move.Window)
            MouseMove(Round(cx + e[5] * cw), Round(cy + e[6] * ch), 0)
        }
        Click(btn (e[4] ? " Down" : " Up"))
        this.Track(btn, e[4])
    }

    static Track(key, down) {
        if down
            this.Held[key] := 1
        else if this.Held.Has(key)
            this.Held.Delete(key)
    }

    static ReleaseAll() {
        for key in this.Held {
            if (key = "Left" || key = "Right")
                Click(key " Up")
            else
                Send("{" key " up}")
        }
        this.Held := Map()
    }

    static Stop(reason := "Gestoppt") {
        if !this.Running
            return
        this.Running := false
        this.ReleaseAll()
        Overlay.Show()
        MainGui.SetState("idle")
        MainGui.SetStatus(reason)
        Logger.Add(reason)
        PageLibrary.Refresh()
    }
}
