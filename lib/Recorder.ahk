; =====================================================================
;  Recorder – nimmt den Weg vom Hive zu einem Feld auf und spielt ihn ab
;  Gespeichert wird: Zeitpunkt (ms) : Taste : gedrückt(1)/losgelassen(0)
; =====================================================================
class Recorder {
    static Active := false
    static Polling := false
    static Target := 1
    static Events := []
    static State := Map()
    static T0 := 0
    static PollFn := 0
    static Tracked := ["w", "a", "s", "d", "space"]

    ; idx = Feld 1-5 (0 = aktives Feld)
    static Toggle(idx := 0) {
        if this.Active
            this.Stop()
        else
            this.Start(idx ? idx : Integer(Settings.Num("ActiveProfile")))
    }

    static Start(idx) {
        if (Macro.Running || Player.Running || MacroRecorder.Active) {
            MainGui.Toast("Erst alles stoppen (F3), dann aufnehmen", "error")
            return
        }
        if !Move.Focus()
            return
        this.Target := idx
        this.Active := true
        this.Polling := false
        this.Events := []
        this.T0 := A_TickCount
        MainGui.SetState("recording")
        PageFields.Refresh()

        ; Reset, damit der Weg immer am Hive mit gleicher Kamera beginnt
        MainGui.SetStatus("Reset … gleich startet die Aufnahme")
        Move.Tap("esc")
        Sleep 400
        Move.Tap("r")
        Sleep 400
        Move.Tap("enter")
        Sleep Settings.Num("RespawnSec") * 1000
        if !this.Active
            return

        for k in this.Tracked
            this.State[k] := 0
        this.Events := []
        this.T0 := A_TickCount
        if !IsObject(this.PollFn)
            this.PollFn := ObjBindMethod(this, "Poll")
        this.Polling := true
        SetTimer(this.PollFn, 10)
        UI.Sound(1000, 150)
        MainGui.SetStatus("Aufnahme: Lauf jetzt zu „" Settings.ProfileName(idx) "“ – am Ziel F4 drücken")
        Logger.Add("Weg-Aufnahme gestartet: " Settings.ProfileName(idx))
    }

    static Poll() {
        now := A_TickCount - this.T0
        for k in this.Tracked {
            down := GetKeyState(Move.Code(k), "P") ? 1 : 0
            if (down != this.State[k]) {
                this.State[k] := down
                this.Events.Push([now, k, down])
            }
        }
    }

    static Stop() {
        if !this.Active
            return
        this.Active := false
        if IsObject(this.PollFn)
            SetTimer(this.PollFn, 0)
        MainGui.SetState("idle")
        if !this.Polling {
            MainGui.SetStatus("Aufnahme abgebrochen")
            PageFields.Refresh()
            return
        }
        this.Polling := false
        dur := A_TickCount - this.T0
        for k in this.Tracked {
            if (this.State.Has(k) && this.State[k])
                this.Events.Push([dur, k, 0])
        }
        if (this.Events.Length = 0) {
            MainGui.SetStatus("Aufnahme leer – nichts gespeichert")
            PageFields.Refresh()
            return
        }
        str := ""
        for i, e in this.Events
            str .= (i > 1 ? "|" : "") e[1] ":" e[2] ":" e[3]
        Settings.Set("Profile" this.Target "Path", str)
        PageFields.Refresh()
        name := Settings.ProfileName(this.Target)
        MainGui.SetStatus("Weg zu „" name "“ gespeichert (" Round(dur / 1000, 1) " s)")
        MainGui.Toast("Weg zu „" name "“ gespeichert", "ok")
        Logger.Add("Weg gespeichert: " name " (" Round(dur / 1000, 1) " s)")
        UI.Sound(1500, 150)
    }

    ; Länge eines gespeicherten Wegs in Sekunden (0 = keiner)
    static Duration(str) {
        if (str = "")
            return 0
        parts := StrSplit(str, "|")
        last := StrSplit(parts[parts.Length], ":")
        return IsNumber(last[1]) ? Round(last[1] / 1000, 1) : 0
    }

    ; Spielt einen Weg ab. false = unterbrochen
    static Play(str) {
        events := []
        for part in StrSplit(str, "|") {
            f := StrSplit(part, ":")
            if (f.Length = 3 && IsNumber(f[1]) && IsNumber(f[3]))
                events.Push([Integer(f[1]), f[2], Integer(f[3])])
        }
        if (events.Length = 0)
            return false
        if !Move.Focus()
            return false
        t0 := A_TickCount
        for e in events {
            while (A_TickCount - t0 < e[1]) {
                if !Macro.Ok() {
                    Move.ReleaseAll()
                    return false
                }
                Sleep 5
            }
            if e[3]
                Move.Down(e[2])
            else
                Move.Up(e[2])
        }
        Move.ReleaseAll()
        return true
    }
}
