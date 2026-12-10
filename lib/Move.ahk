; =====================================================================
;  Move – Tastendrücke, Reset, Sprinkler, Auto-Klick
;  Tasten werden als Scancodes gesendet (Roblox erkennt diese zuverlässig)
; =====================================================================
class Move {
    static Window := "ahk_exe RobloxPlayerBeta.exe"
    static Keys := Map(
        "w", "sc011", "a", "sc01E", "s", "sc01F", "d", "sc020",
        "e", "sc012", "r", "sc013", "space", "sc039",
        "esc", "sc001", "enter", "sc01C",
        "1", "sc002", "2", "sc003", "3", "sc004", "4", "sc005",
        "5", "sc006", "6", "sc007", "7", "sc008"
    )
    static ClickFn := 0

    static Code(k) {
        k := String(k)
        return this.Keys.Has(k) ? this.Keys[k] : k
    }

    static RobloxActive() {
        return WinActive(this.Window) != 0
    }

    ; Roblox in den Vordergrund holen
    static Focus() {
        if WinActive(this.Window)
            return true
        if WinExist(this.Window) {
            WinActivate(this.Window)
            if WinWaitActive(this.Window, , 2)
                return true
        }
        MainGui.SetStatus("Roblox nicht gefunden – bitte Bee Swarm Simulator öffnen")
        return false
    }

    static Down(k) {
        Send("{" this.Code(k) " down}")
    }

    static Up(k) {
        Send("{" this.Code(k) " up}")
    }

    static Tap(k) {
        if !this.Focus()
            return false
        this.Down(k)
        Sleep 60
        this.Up(k)
        return true
    }

    static ReleaseAll() {
        for k in ["w", "a", "s", "d", "space"]
            this.Up(k)
        this.StopClicking()
    }

    ; Wartet ms Millisekunden. false = durch Stop/Pause unterbrochen
    static Wait(ms) {
        t0 := A_TickCount
        while (A_TickCount - t0 < ms) {
            if !Macro.Ok()
                return false
            Sleep 20
        }
        return true
    }

    ; Hält eine oder mehrere Tasten, z. B. "w" oder "wd" (diagonal)
    static Hold(keys, ms) {
        if !this.Focus()
            return this.Wait(ms)
        list := []
        Loop Parse keys
            list.Push(A_LoopField)
        for k in list
            this.Down(k)
        ok := this.Wait(ms)
        for k in list
            this.Up(k)
        return ok
    }

    ; Charakter zurücksetzen -> spawnt am eigenen Hive
    static Reset() {
        if !this.Focus() {
            this.Wait(2000)
            return false
        }
        this.ReleaseAll()
        this.Tap("esc")
        if !this.Wait(400)
            return false
        this.Tap("r")
        if !this.Wait(400)
            return false
        this.Tap("enter")
        return this.Wait(Settings.Num("RespawnSec") * 1000)
    }

    ; Mehrere Sprinkler setzen, dazwischen ein kleines Stück laufen
    static PlaceSprinklers(key, count, unit) {
        dirs := ["w", "d", "s", "a"]
        Loop count {
            if !this.Tap(key)
                return false
            if !this.Wait(700)
                return false
            if (A_Index < count) {
                if !this.Hold(dirs[Mod(A_Index - 1, 4) + 1], Round(unit * 0.5))
                    return false
            }
        }
        return true
    }

    ; Auto-Klick (sammelt mit dem Sammler-Werkzeug)
    static StartClicking() {
        if !IsObject(this.ClickFn)
            this.ClickFn := ObjBindMethod(this, "DoClick")
        try {
            WinGetPos(&x, &y, &w, &h, this.Window)
            MouseMove(x + w // 2, y + h // 2 + h // 6, 0)
        }
        SetTimer(this.ClickFn, 120)
    }

    static StopClicking() {
        if IsObject(this.ClickFn)
            SetTimer(this.ClickFn, 0)
    }

    static DoClick() {
        if (Macro.Ok() && WinActive(this.Window))
            Click()
    }
}
