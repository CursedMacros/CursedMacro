; =====================================================================
;  Settings – lädt und speichert alle Einstellungen in settings.ini
; =====================================================================
class Settings {
    static File := A_ScriptDir "\settings.ini"
    static Data := Map()
    static Defaults := Map()

    static Init() {
        d := Map(
            ; Farmen
            "Pattern",           "Zickzack",
            "PatternSize",       "Mittel",
            "GatherSec",         120,
            "AutoClick",         1,
            "Sprinkler",         1,
            "SprinklerKey",      "1",
            "SprinklerCount",    1,
            "WalkSpeed",         25,
            "RespawnSec",        8,
            "ConvertSec",        30,
            "PressE",            1,
            "ActiveProfile",     1,
            "Rotate",            0,
            "AutoStopMin",       0,
            ; Macros
            "PlayLoops",         1,
            "PlaySpeed",         100,
            "RecMouse",          1,
            "RecCountdown",      1,
            ; Programm
            "AlwaysOnTop",       1,
            "Overlay",           1,
            "Sounds",            1,
            "AccentName",        "Lila",
            ; Discord
            "WebhookOn",         0,
            "WebhookUrl",        "",
            "WebhookEveryRound", 1,
            ; Statistik (gesamt)
            "TotalRounds",       0,
            "TotalSeconds",      0
        )
        Loop 5 {
            d["Profile" A_Index "Name"] := "Feld " A_Index
            d["Profile" A_Index "Path"] := ""
        }
        Loop 7 {
            d["Hotbar" A_Index "On"] := 0
            d["Hotbar" A_Index "Sec"] := 60
        }
        this.Defaults := d
    }

    static Load() {
        this.Init()
        for key, def in this.Defaults
            this.Data[key] := IniRead(this.File, "Settings", key, def)
        ; Weg aus Version 1.x übernehmen
        old := IniRead(this.File, "Settings", "Path", "")
        if (old != "" && this.Data["Profile1Path"] = "") {
            this.Set("Profile1Path", old)
            IniDelete(this.File, "Settings", "Path")
        }
    }

    static Get(key) {
        return this.Data.Has(key) ? this.Data[key] : this.Defaults[key]
    }

    ; Zahl lesen – bei ungültigem Wert wird der Standardwert benutzt
    static Num(key) {
        v := this.Get(key)
        return IsNumber(v) ? Number(v) : Number(this.Defaults[key])
    }

    static Set(key, val) {
        this.Data[key] := val
        IniWrite(val, this.File, "Settings", key)
    }

    static ProfileName(i) {
        return this.Get("Profile" i "Name")
    }

    static ProfilePath(i) {
        return this.Get("Profile" i "Path")
    }
}
