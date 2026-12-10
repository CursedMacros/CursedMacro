; =====================================================================
;  Webhook – Benachrichtigungen an einen Discord-Kanal
; =====================================================================
class Webhook {
    static Valid(url) {
        return RegExMatch(url, "i)^https://(canary\.|ptb\.)?discord(app)?\.com/api/webhooks/\d+/[\w-]+") > 0
    }

    ; force = auch senden, wenn Benachrichtigungen ausgeschaltet sind (Test)
    static Send(msg, force := false) {
        url := Settings.Get("WebhookUrl")
        if ((!force && !Settings.Num("WebhookOn")) || !this.Valid(url))
            return false
        body := '{"content":"' this.Escape("**CursedMacro** – " msg) '"}'
        try {
            req := ComObject("WinHttp.WinHttpRequest.5.1")
            req.SetTimeouts(3000, 3000, 3000, 3000)
            req.Open("POST", url, false)
            req.SetRequestHeader("Content-Type", "application/json; charset=utf-8")
            req.Send(body)
            return (req.Status >= 200 && req.Status < 300)
        } catch {
            return false
        }
    }

    static Escape(s) {
        s := StrReplace(s, "\", "\\")
        s := StrReplace(s, '"', '\"')
        s := StrReplace(s, "`r", "")
        s := StrReplace(s, "`n", "\n")
        return s
    }

    ; URL für die Anzeige kürzen (der geheime Teil wird nicht gezeigt)
    static Masked(url) {
        if !this.Valid(url)
            return "nicht festgelegt"
        parts := StrSplit(url, "/")
        return "✔  …/webhooks/" parts[parts.Length - 1] "/••••••••"
    }
}
