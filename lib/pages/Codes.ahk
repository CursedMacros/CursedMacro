; =====================================================================
;  Seite: Macro-Codes (einlösen und teilen)
; =====================================================================
class PageCodes {
    static C := Map()
    static Pending := 0

    static Build() {
        x := MainGui.CX
        w := MainGui.CW
        cw := w - 36
        MainGui.BeginPage("Codes", "Macro-Codes", "Teile deine Macros mit Freunden – oder lös einen Code ein")

        ; --- Einlösen ---
        MainGui.Card(x, 80, w, 276, "Code einlösen")
        UI.Text("x18 y46 w" cw " h40", "Hat dir jemand einen CursedMacro-Code geschickt? Kopier ihn (Strg+C) und klick auf „Aus Zwischenablage einfügen“.", Theme.Muted, 9)
        UI.Button(18, 92, 260, 40, "Aus Zwischenablage einfügen", (*) => PageCodes.FromClipboard(), "accent")
        UI.Button(290, 92, 180, 40, "Code eintippen", (*) => PageCodes.FromInput())
        this.C["Preview"] := UI.Text("x18 y146 w" cw " h64", "", Theme.Muted, 10, Theme.FontSymbol, Theme.Field)
        this.C["Add"] := UI.Button(18, 222, 260, 38, "Zur Bibliothek hinzufügen", (*) => PageCodes.AddPending(), "normal")

        ; --- Teilen ---
        MainGui.Card(x, 370, w, 230, "Code teilen")
        UI.Text("x18 y46 w" cw " h36", "Wähle in der Bibliothek ein Macro aus. Mit einem Klick landet sein Code in deiner Zwischenablage – einfach in Discord einfügen.", Theme.Muted, 9)
        this.C["Sel"] := UI.Text("x18 y90 w" cw " h38 +0x200", "", Theme.Text, 10, Theme.FontSemi, Theme.Field)
        UI.Button(18, 138, 260, 40, "Code kopieren", (*) => PageCodes.CopySelected(), "accent")
        this.C["CodePrev"] := UI.Text("x18 y190 w" cw " h22 +0x200", "", Theme.Dim, 8, Theme.FontMono)
        this.ShowPending()
    }

    static Refresh() {
        m := Library.Current()
        if !this.C.Has("Sel")
            return
        if IsObject(m) {
            this.C["Sel"].Value := "   " m.name "   ·   " Library.Summary(m)
            code := Codec.ToCode(m)
            this.C["CodePrev"].Value := SubStr(code, 1, 70) (StrLen(code) > 70 ? " …" : "") "   (" StrLen(code) " Zeichen)"
        } else {
            this.C["Sel"].Value := "   Kein Macro ausgewählt"
            this.C["CodePrev"].Value := ""
        }
    }

    static FromClipboard() {
        this.Load(A_Clipboard)
    }

    static FromInput() {
        MainGui.OwnDialogs()
        ib := InputBox("Code einfügen (beginnt mit CURSED1-):", "Code eingeben", "w520 h130")
        if (ib.Result = "OK")
            this.Load(ib.Value)
    }

    static Load(code) {
        code := Trim(code)
        if (code = "") {
            this.Pending := 0
            this.ShowPending("✘   Die Zwischenablage ist leer.")
            return
        }
        m := Codec.FromCode(code)
        if !IsObject(m) {
            this.Pending := 0
            this.ShowPending("✘   Das ist kein gültiger CursedMacro-Code (oder er wurde beim Kopieren abgeschnitten).")
            UI.Sound(400, 150)
            return
        }
        this.Pending := m
        this.ShowPending()
    }

    static ShowPending(err := "") {
        p := this.C["Preview"]
        if (err != "") {
            p.Value := "`n   " err
            p.SetFont("c" Theme.Red)
            UI.SetKind(this.C["Add"], "normal")
            return
        }
        if !IsObject(this.Pending) {
            p.Value := "`n   Noch kein Code eingefügt."
            p.SetFont("c" Theme.Muted)
            UI.SetKind(this.C["Add"], "normal")
            return
        }
        m := this.Pending
        p.Value := "`n   ✔   " m.name "`n        " Library.Summary(m) "   ·   " m.desc
        p.SetFont("c" Theme.Text)
        UI.SetKind(this.C["Add"], "green")
    }

    static AddPending() {
        if !IsObject(this.Pending) {
            MainGui.Toast("Erst einen gültigen Code einfügen", "error")
            return
        }
        m := this.Pending
        this.Pending := 0
        Library.Add(m)
        Logger.Add("Macro aus Code hinzugefügt: " m.name)
        MainGui.Toast("„" m.name "“ ist jetzt in der Bibliothek", "ok")
        this.ShowPending()
        PageLibrary.ShowSelected()
        MainGui.ShowPage("Bibliothek")
    }

    static CopySelected() {
        PageLibrary.CopyCode()
    }
}
