; =====================================================================
;  Prefabs – vorgefertigte Macros
;  Werden beim Start erzeugt (nicht aufgenommen), daher immer sauber.
; =====================================================================
class Prefabs {
    static All() {
        list := []
        list.Push(this.Make("Anti-AFK",
            "Drückt jede Minute einmal die Leertaste, damit du nicht wegen Inaktivität gekickt wirst. Auf „Endlos“ stellen.",
            MacroBuilder().Wait(55000).Key("space")))
        list.Push(this.Make("Auto-Klicker",
            "Klickt schnell in die Bildschirmmitte – zum Sammeln mit dem Werkzeug. Auf „Endlos“ stellen.",
            MacroBuilder().Clicks(25, 80)))
        for name in Patterns.List {
            list.Push(this.Make("Sammeln: " name,
                "Läuft das Muster „" name "“ an Ort und Stelle. Stell dich vorher ins Feld.",
                MacroBuilder().Pattern(name, 1000, false)))
        }
        list.Push(this.Make("Sammeln + Klicken",
            "Zickzack-Muster und gleichzeitig dauerhaft klicken – sammelt am meisten.",
            MacroBuilder().Pattern("Zickzack", 1000, true)))
        list.Push(this.Make("Kreis laufen",
            "Läuft einen gleichmäßigen Kreis. Gut für runde Felder.",
            MacroBuilder().Circle(450)))
        list.Push(this.Make("Honig machen",
            "Drückt E am Hive und wartet 30 Sekunden, bis der Pollen umgewandelt ist.",
            MacroBuilder().Key("e").Wait(30000)))
        list.Push(this.Make("Reset zum Hive",
            "Setzt deinen Charakter zurück – du spawnst an deinem Hive.",
            MacroBuilder().Key("esc").Wait(400).Key("r").Wait(400).Key("enter").Wait(500)))
        list.Push(this.Make("Hotbar 1–7",
            "Drückt einmal alle Hotbar-Slots von 1 bis 7 (z. B. für Items).",
            MacroBuilder().Key("1").Wait(150).Key("2").Wait(150).Key("3").Wait(150).Key("4").Wait(150).Key("5").Wait(150).Key("6").Wait(150).Key("7")))
        list.Push(this.Make("Sprinkler setzen",
            "Drückt Slot 1 – dort liegt bei den meisten der Sprinkler.",
            MacroBuilder().Key("1").Wait(300)))
        list.Push(this.Make("Springend vorwärts",
            "Läuft 3 Sekunden geradeaus und springt dabei. Schneller über Hindernisse.",
            MacroBuilder().RunJump(3000)))
        return list
    }

    static Make(name, desc, builder) {
        return {name: name, desc: desc, events: builder.ev, builtin: true, file: ""}
    }
}

; ---------------------------------------------------------------------
;  MacroBuilder – baut Aktionslisten Schritt für Schritt
; ---------------------------------------------------------------------
class MacroBuilder {
    __New() {
        this.t := 0
        this.ev := []
    }

    Wait(ms) {
        this.t += ms
        return this
    }

    ; Taste kurz drücken
    Key(k, holdMs := 60) {
        sc := Move.Code(k)
        this.ev.Push([this.t, "k", sc, 1])
        this.t += holdMs
        this.ev.Push([this.t, "k", sc, 0])
        this.t += 40
        return this
    }

    ; Eine oder mehrere Tasten halten ("w", "wd"), optional dabei klicken
    Hold(keys, ms, clicking := false) {
        list := []
        Loop Parse keys
            list.Push(Move.Code(A_LoopField))
        for sc in list
            this.ev.Push([this.t, "k", sc, 1])
        if clicking {
            c := 30
            while (c + 40 < ms) {
                this.ev.Push([this.t + c, "m", "L", 1, 0.5, 0.6])
                this.ev.Push([this.t + c + 40, "m", "L", 0, 0.5, 0.6])
                c += 120
            }
        }
        this.t += ms
        for sc in list
            this.ev.Push([this.t, "k", sc, 0])
        this.t += 30
        return this
    }

    Clicks(count, gapMs) {
        Loop count {
            this.ev.Push([this.t, "m", "L", 1, 0.5, 0.6])
            this.t += 40
            this.ev.Push([this.t, "m", "L", 0, 0.5, 0.6])
            this.t += gapMs
        }
        return this
    }

    Pattern(name, unit, clicking) {
        for step in Patterns.Get(name)
            this.Hold(step[1], Round(unit * step[2]), clicking)
        return this
    }

    Circle(stepMs) {
        for k in ["w", "wd", "d", "sd", "s", "sa", "a", "wa"]
            this.Hold(k, stepMs)
        return this
    }

    RunJump(ms) {
        w := Move.Code("w")
        sp := Move.Code("space")
        this.ev.Push([this.t, "k", w, 1])
        j := 200
        while (j + 100 < ms) {
            this.ev.Push([this.t + j, "k", sp, 1])
            this.ev.Push([this.t + j + 100, "k", sp, 0])
            j += 700
        }
        this.t += ms
        this.ev.Push([this.t, "k", w, 0])
        this.t += 30
        return this
    }
}
