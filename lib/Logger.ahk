; =====================================================================
;  Logger – Protokoll mit Zeitstempel
; =====================================================================
class Logger {
    static Lines := []

    static Add(msg) {
        this.Lines.Push(FormatTime(, "HH:mm:ss") "   " msg)
        if (this.Lines.Length > 200)
            this.Lines.RemoveAt(1)
        MainGui.RefreshLog()
    }

    static Clear() {
        this.Lines := []
        MainGui.RefreshLog()
    }

    ; Die letzten n Zeilen als Text
    static Last(n) {
        out := ""
        first := Max(1, this.Lines.Length - n + 1)
        Loop this.Lines.Length - first + 1
            out .= (A_Index > 1 ? "`n" : "") this.Lines[first + A_Index - 1]
        return out
    }
}
