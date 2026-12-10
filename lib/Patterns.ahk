; =====================================================================
;  Patterns – Laufmuster im Feld
;  Jeder Schritt: [Tasten, Faktor]. Faktor x Grundlänge = Dauer.
;  Alle Muster heben sich auf, man bleibt also ungefähr an derselben Stelle.
; =====================================================================
class Patterns {
    static List := ["Zickzack", "Schlange", "Quadrat", "Diagonal", "Kreuz"]
    static Sizes := ["Klein", "Mittel", "Groß"]

    static Get(name) {
        switch name {
            case "Schlange":
                return [["a", 1.2], ["w", 0.2], ["d", 1.2], ["w", 0.2], ["a", 1.2], ["w", 0.2], ["d", 1.2], ["s", 0.6]]
            case "Quadrat":
                return [["w", 1], ["d", 1], ["s", 1], ["a", 1]]
            case "Diagonal":
                return [["wd", 1], ["sa", 1], ["wa", 1], ["sd", 1]]
            case "Kreuz":
                return [["w", 1], ["s", 2], ["w", 1], ["d", 1], ["a", 2], ["d", 1]]
            default:
                return [["a", 1], ["w", 0.25], ["d", 1], ["w", 0.25], ["a", 1], ["s", 0.25], ["d", 1], ["s", 0.25]]
        }
    }

    ; Grundlänge eines Schritts in Millisekunden
    static Unit(size) {
        switch size {
            case "Klein":
                return 600
            case "Groß":
                return 1500
            default:
                return 1000
        }
    }
}
