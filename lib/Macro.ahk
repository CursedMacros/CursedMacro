; =====================================================================
;  Macro – das Farmen
;  Reset (-> Hive) -> Umwandeln -> Weg zum Feld -> Sprinkler -> Sammeln
; =====================================================================
class Macro {
    static Running := false
    static Paused := false
    static Rounds := 0
    static RoundSum := 0
    static StartTick := 0
    static Profile := 0
    static HotbarLast := Map()
    static RunFn := 0

    static Ok() {
        return this.Running && !this.Paused
    }

    ; ---------------- Steuerung ----------------
    static Start() {
        if this.Running {
            if this.Paused
                this.TogglePause()
            return
        }
        if (Recorder.Active || MacroRecorder.Active || Player.Running) {
            MainGui.Toast("Erst die laufende Aufnahme / das Macro stoppen", "error")
            return
        }
        this.Profile := 0
        if !this.PickProfile() {
            MainGui.SetStatus("Bitte zuerst einen Weg aufnehmen (Seite „Felder“ oder F4)")
            MainGui.Toast("Noch kein Weg aufgenommen", "error")
            UI.Sound(400, 200)
            return
        }
        this.Running := true
        this.Paused := false
        this.Rounds := 0
        this.RoundSum := 0
        this.StartTick := A_TickCount
        this.HotbarLast := Map()
        MainGui.SetState("running")
        Logger.Add("Farmen gestartet")
        Webhook.Send("Farmen gestartet")
        Overlay.Show()
        if !IsObject(this.RunFn)
            this.RunFn := ObjBindMethod(this, "Run")
        SetTimer(this.RunFn, -1)
    }

    static Stop(reason := "Gestoppt") {
        if !this.Running
            return
        this.Running := false
        this.Paused := false
        Move.ReleaseAll()
        Overlay.Show()
        MainGui.SetState("idle")
        MainGui.SetStatus(reason)
        Logger.Add(reason " – " this.Rounds " Runden, " MainGui.Duration(A_TickCount - this.StartTick))
        Webhook.Send(reason " – " this.Rounds " Runden in " MainGui.Duration(A_TickCount - this.StartTick))
    }

    static TogglePause() {
        if !this.Running
            return
        this.Paused := !this.Paused
        if this.Paused {
            Move.ReleaseAll()
            MainGui.SetState("paused")
            MainGui.SetStatus("Pausiert – F2 zum Weitermachen")
            Logger.Add("Pausiert")
        } else {
            MainGui.SetState("running")
            MainGui.SetStatus("Weiter – Runde startet neu")
            Logger.Add("Fortgesetzt")
        }
    }

    ; ---------------- Felder ----------------
    static Recorded() {
        list := []
        Loop 5 {
            if (Settings.ProfilePath(A_Index) != "")
                list.Push(A_Index)
        }
        return list
    }

    ; Welches Feld als Nächstes? (0 = keins aufgenommen)
    static PickProfile() {
        if !Settings.Num("Rotate") {
            a := Integer(Settings.Num("ActiveProfile"))
            return (Settings.ProfilePath(a) != "") ? a : 0
        }
        list := this.Recorded()
        if (list.Length = 0)
            return 0
        for i in list {
            if (i > this.Profile)
                return i
        }
        return list[1]
    }

    ; ---------------- Hauptschleife ----------------
    static Run() {
        while this.Running {
            if this.Paused {
                Sleep 100
                continue
            }
            limit := Settings.Num("AutoStopMin")
            if (limit > 0 && A_TickCount - this.StartTick >= limit * 60000) {
                this.Stop("Auto-Stop nach " limit " Min.")
                break
            }
            p := this.PickProfile()
            if !p {
                this.Stop("Kein Weg aufgenommen")
                break
            }
            this.Profile := p
            t0 := A_TickCount
            if this.Cycle(p) {
                dur := A_TickCount - t0
                this.Rounds += 1
                this.RoundSum += dur
                Settings.Set("TotalRounds", Integer(Settings.Num("TotalRounds")) + 1)
                Settings.Set("TotalSeconds", Integer(Settings.Num("TotalSeconds")) + dur // 1000)
                Logger.Add("Runde " this.Rounds " fertig (" Settings.ProfileName(p) ")")
                if Settings.Num("WebhookEveryRound")
                    Webhook.Send("Runde " this.Rounds " fertig (" Settings.ProfileName(p) ") – Laufzeit " MainGui.Duration(A_TickCount - this.StartTick))
                MainGui.Tick()
            } else {
                Move.ReleaseAll()
            }
        }
        Move.ReleaseAll()
    }

    ; Eine komplette Runde. false = unterbrochen
    static Cycle(p) {
        name := Settings.ProfileName(p)
        MainGui.SetStatus("Reset – zurück zum Hive")
        if !Move.Reset()
            return false

        if (this.Rounds > 0 && !this.Convert())
            return false

        MainGui.SetStatus("Laufe zu „" name "“")
        if !Recorder.Play(Settings.ProfilePath(p))
            return false

        unit := this.Unit()
        if Settings.Num("Sprinkler") {
            MainGui.SetStatus("Sprinkler setzen")
            if !Move.PlaceSprinklers(Settings.Get("SprinklerKey"), Integer(Settings.Num("SprinklerCount")), unit)
                return false
        }
        return this.Gather(name, unit)
    }

    ; Grundlänge eines Musterschritts (abhängig vom Walkspeed)
    static Unit() {
        return Patterns.Unit(Settings.Get("PatternSize")) * (25 / Max(Settings.Num("WalkSpeed"), 1))
    }

    static Convert() {
        if Settings.Num("PressE")
            Move.Tap("e")
        total := Settings.Num("ConvertSec") * 1000
        t0 := A_TickCount
        while (A_TickCount - t0 < total) {
            if !this.Ok()
                return false
            MainGui.SetStatus("Umwandeln … noch " Ceil((total - (A_TickCount - t0)) / 1000) " s")
            Sleep 250
        }
        return true
    }

    static Gather(name, unit) {
        steps := Patterns.Get(Settings.Get("Pattern"))
        total := Settings.Num("GatherSec") * 1000
        if Settings.Num("AutoClick")
            Move.StartClicking()
        ok := this.GatherLoop(name, steps, unit, total)
        Move.StopClicking()
        return ok
    }

    static GatherLoop(name, steps, unit, total) {
        t0 := A_TickCount
        Loop {
            for step in steps {
                elapsed := A_TickCount - t0
                if (elapsed >= total)
                    return true
                if !this.Ok()
                    return false
                this.UseHotbar()
                MainGui.SetStatus("Sammeln in „" name "“ – noch " Ceil((total - elapsed) / 1000) " s")
                if !Move.Hold(step[1], Round(unit * step[2]))
                    return false
            }
        }
    }

    ; Hotbar-Slots im eingestellten Abstand drücken
    static UseHotbar() {
        Loop 7 {
            if !Settings.Num("Hotbar" A_Index "On")
                continue
            last := this.HotbarLast.Has(A_Index) ? this.HotbarLast[A_Index] : 0
            if (last = 0 || A_TickCount - last >= Settings.Num("Hotbar" A_Index "Sec") * 1000) {
                Move.Tap(String(A_Index))
                this.HotbarLast[A_Index] := A_TickCount
            }
        }
    }
}
