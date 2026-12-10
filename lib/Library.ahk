; =====================================================================
;  Library – alle Macros (vorgefertigte + eigene)
;  Eigene Macros liegen als Code im Ordner macros\ (*.cmacro)
; =====================================================================
class Library {
    static Dir := A_ScriptDir "\macros"
    static Items := []
    static Selected := 1

    static Load() {
        this.Items := Prefabs.All()
        if !DirExist(this.Dir)
            DirCreate(this.Dir)
        Loop Files this.Dir "\*.cmacro" {
            try {
                m := Codec.FromCode(FileRead(A_LoopFileFullPath, "UTF-8"))
                if IsObject(m) {
                    m.builtin := false
                    m.file := A_LoopFileFullPath
                    this.Items.Push(m)
                }
            }
        }
        this.Selected := Max(1, Min(this.Selected, this.Items.Length))
    }

    static Count() {
        return this.Items.Length
    }

    static Get(i) {
        return (i >= 1 && i <= this.Items.Length) ? this.Items[i] : 0
    }

    static Current() {
        return this.Get(this.Selected)
    }

    ; Neues eigenes Macro hinzufügen und auswählen
    static Add(m) {
        m.builtin := false
        m.file := ""
        this.Save(m)
        this.Items.Push(m)
        this.Selected := this.Items.Length
    }

    ; Eigenes Macro (neu) in eine Datei schreiben
    static Save(m) {
        if !DirExist(this.Dir)
            DirCreate(this.Dir)
        if (m.file != "" && FileExist(m.file))
            FileDelete(m.file)
        m.file := this.Dir "\" this.SafeName(m.name) "_" A_Now A_MSec ".cmacro"
        FileAppend(Codec.ToCode(m), m.file, "UTF-8-RAW")
    }

    static Rename(i, name) {
        m := this.Get(i)
        if (!IsObject(m) || m.builtin)
            return false
        m.name := SubStr(name, 1, 40)
        this.Save(m)
        return true
    }

    static Delete(i) {
        m := this.Get(i)
        if (!IsObject(m) || m.builtin)
            return false
        try FileDelete(m.file)
        this.Items.RemoveAt(i)
        this.Selected := Max(1, Min(this.Selected, this.Items.Length))
        return true
    }

    static Duplicate(i) {
        m := this.Get(i)
        if !IsObject(m)
            return false
        copy := {name: SubStr("Kopie von " m.name, 1, 40), desc: m.desc, events: m.events, builtin: false, file: ""}
        this.Add(copy)
        return true
    }

    ; ---------------- Infos ----------------
    static Duration(m) {
        return (m.events.Length > 0) ? Round(m.events[m.events.Length][1] / 1000, 1) : 0
    }

    ; Anzahl Aktionen (nur "gedrückt"-Ereignisse)
    static Actions(m) {
        n := 0
        for e in m.events {
            if e[4]
                n += 1
        }
        return n
    }

    static Summary(m) {
        return this.Duration(m) " s  ·  " this.Actions(m) " Aktionen"
    }

    static SafeName(name) {
        s := RegExReplace(name, "[^\wäöüÄÖÜß\- ]", "")
        s := StrReplace(Trim(s), " ", "_")
        return (s = "") ? "Macro" : SubStr(s, 1, 30)
    }
}
