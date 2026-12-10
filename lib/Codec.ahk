; =====================================================================
;  Codec – verwandelt Macros in teilbare Codes und zurück
;
;  Code-Aufbau:  CURSED1-<Base64>-<Prüfsumme>
;  Inhalt:       N=Name / D=Beschreibung / E=Aktionen
;  Aktion Taste: Zeit,k,Scancode,1|0
;  Aktion Maus:  Zeit,m,L|R,1|0,x,y   (x/y = 0..1 im Roblox-Fenster)
;
;  Sicherheit: Aus Codes werden nur normale Spieltasten übernommen
;  (Buchstaben, Zahlen, Leertaste, Shift, Strg, Tab, Enter, Esc, Pfeile).
; =====================================================================
class Codec {
    static Prefix := "CURSED1-"
    static MaxEvents := 20000
    static MaxTime := 7200000     ; 2 Stunden

    ; ---------------- erlaubte Tasten ----------------
    static Allowed(sc) {
        if !RegExMatch(sc, "^sc([0-9A-F]{3})$", &m)
            return false
        n := Integer("0x" m[1])
        return (n >= 0x02 && n <= 0x0B)       ; 1-0
            || (n >= 0x10 && n <= 0x19)       ; Q-P
            || (n >= 0x1E && n <= 0x26)       ; A-L
            || (n >= 0x2C && n <= 0x32)       ; Z-M
            || n = 0x39 || n = 0x2A || n = 0x1D || n = 0x0F || n = 0x1C || n = 0x01
            || n = 0x148 || n = 0x150 || n = 0x14B || n = 0x14D
    }

    ; ---------------- Macro <-> Text ----------------
    static Serialize(m) {
        ev := ""
        for i, e in m.events
            ev .= (i > 1 ? ";" : "") this.EventStr(e)
        return "N=" this.Clean(m.name) "`nD=" this.Clean(m.desc) "`nE=" ev
    }

    static EventStr(e) {
        if (e[2] = "k")
            return e[1] ",k," e[3] "," e[4]
        return e[1] ",m," e[3] "," e[4] "," Round(e[5], 4) "," Round(e[6], 4)
    }

    static Clean(s) {
        return Trim(StrReplace(StrReplace(String(s), "`r", ""), "`n", " "))
    }

    ; Text -> Macro-Objekt (0 = ungültig)
    static Parse(text) {
        name := "", desc := "", evStr := ""
        for line in StrSplit(text, "`n", "`r") {
            if (SubStr(line, 1, 2) = "N=")
                name := SubStr(line, 3)
            else if (SubStr(line, 1, 2) = "D=")
                desc := SubStr(line, 3)
            else if (SubStr(line, 1, 2) = "E=")
                evStr := SubStr(line, 3)
        }
        if (name = "" || evStr = "")
            return 0
        events := []
        lastT := 0
        for part in StrSplit(evStr, ";") {
            f := StrSplit(part, ",")
            if (f.Length < 4 || !IsInteger(f[1]))
                return 0
            t := Integer(f[1])
            if (t < lastT || t > this.MaxTime)
                return 0
            lastT := t
            if (f[2] = "k" && f.Length = 4) {
                if (!this.Allowed(f[3]) || (f[4] != "0" && f[4] != "1"))
                    return 0
                events.Push([t, "k", f[3], Integer(f[4])])
            } else if (f[2] = "m" && f.Length = 6) {
                if ((f[3] != "L" && f[3] != "R") || (f[4] != "0" && f[4] != "1"))
                    return 0
                if (!IsNumber(f[5]) || !IsNumber(f[6]))
                    return 0
                x := Number(f[5]), y := Number(f[6])
                if (x < 0 || x > 1 || y < 0 || y > 1)
                    return 0
                events.Push([t, "m", f[3], Integer(f[4]), x, y])
            } else {
                return 0
            }
            if (events.Length > this.MaxEvents)
                return 0
        }
        return {name: SubStr(name, 1, 40), desc: SubStr(desc, 1, 200), events: events, builtin: false, file: ""}
    }

    ; ---------------- Code ----------------
    static ToCode(m) {
        b64 := this.B64Encode(this.Serialize(m))
        return this.Prefix b64 "-" this.Checksum(b64)
    }

    ; Code -> Macro-Objekt (0 = ungültig)
    static FromCode(code) {
        code := RegExReplace(code, "\s+")
        if (SubStr(code, 1, StrLen(this.Prefix)) != this.Prefix)
            return 0
        rest := SubStr(code, StrLen(this.Prefix) + 1)
        pos := InStr(rest, "-", , -1)
        if !pos
            return 0
        b64 := SubStr(rest, 1, pos - 1)
        sum := SubStr(rest, pos + 1)
        if (b64 = "" || sum != this.Checksum(b64))
            return 0
        text := this.B64Decode(b64)
        if (text = "")
            return 0
        return this.Parse(text)
    }

    static Checksum(s) {
        h := 5381
        Loop Parse s
            h := Mod(h * 33 + Ord(A_LoopField), 0xFFFFFF)
        return Format("{:06X}", h)
    }

    ; ---------------- Base64 (Windows crypt32) ----------------
    static B64Encode(str) {
        size := StrPut(str, "UTF-8") - 1
        buf := Buffer(size + 1, 0)
        StrPut(str, buf, "UTF-8")
        flags := 0x40000001            ; BASE64 ohne Zeilenumbrüche
        chars := 0
        DllCall("crypt32\CryptBinaryToStringW", "ptr", buf, "uint", size, "uint", flags, "ptr", 0, "uint*", &chars)
        out := Buffer(chars * 2, 0)
        DllCall("crypt32\CryptBinaryToStringW", "ptr", buf, "uint", size, "uint", flags, "ptr", out, "uint*", &chars)
        return StrGet(out, "UTF-16")
    }

    static B64Decode(b64) {
        bytes := 0
        if !DllCall("crypt32\CryptStringToBinaryW", "str", b64, "uint", 0, "uint", 0x1, "ptr", 0, "uint*", &bytes, "ptr", 0, "ptr", 0)
            return ""
        buf := Buffer(bytes + 1, 0)
        if !DllCall("crypt32\CryptStringToBinaryW", "str", b64, "uint", 0, "uint", 0x1, "ptr", buf, "uint*", &bytes, "ptr", 0, "ptr", 0)
            return ""
        return StrGet(buf, "UTF-8")
    }
}
