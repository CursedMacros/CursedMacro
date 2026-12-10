; =====================================================================
;  Seite: Discord-Benachrichtigungen
; =====================================================================
class PageDiscord {
    static C := Map()

    static Build() {
        x := MainGui.CX
        w := MainGui.CW
        cw := w - 36
        MainGui.BeginPage("Discord", "Discord", "Benachrichtigungen über einen Discord-Webhook")

        MainGui.Card(x, 80, w, 136, "Benachrichtigungen")
        UI.Toggle(18, 50, "WebhookOn", "Benachrichtigungen senden", cw - 66)
        UI.Toggle(18, 88, "WebhookEveryRound", "Nach jeder fertigen Runde melden", cw - 66)

        MainGui.Card(x, 230, w, 196, "Webhook-URL")
        this.C["Url"] := UI.Text("x18 y48 w" cw " h36 +0x200", "", Theme.Text, 10, Theme.FontSymbol, Theme.Field)
        bw := (cw - 24) // 3
        UI.Button(18, 96, bw, 38, "URL festlegen", (*) => PageDiscord.SetUrl(), "accent")
        UI.Button(18 + bw + 12, 96, bw, 38, "Test senden", (*) => PageDiscord.Test())
        UI.Button(18 + 2 * (bw + 12), 96, bw, 38, "Entfernen", (*) => PageDiscord.Clear())
        this.C["Result"] := UI.Text("x18 y146 w" cw " h30 +0x200", "", Theme.Muted, 9, Theme.FontSymbol)

        MainGui.Card(x, 440, w, 160, "So bekommst du eine URL")
        UI.Text("x18 y46 w" cw " h100", "1.  Im Discord-Server einen Kanal bearbeiten (Zahnrad)`n2.  Integrationen  →  Webhooks  →  Neuer Webhook`n3.  „Webhook-URL kopieren“ und hier bei „URL festlegen“ einfügen`n`nGesendet werden: Start, Stopp und – wenn eingeschaltet – jede fertige Runde.", Theme.Muted, 9)
        this.RefreshUrl()
    }

    static RefreshUrl() {
        this.C["Url"].Value := "   " Webhook.Masked(Settings.Get("WebhookUrl"))
    }

    static Result(txt, color) {
        this.C["Result"].Value := txt
        this.C["Result"].SetFont("c" color)
    }

    static SetUrl() {
        MainGui.OwnDialogs()
        ib := InputBox("Discord-Webhook-URL einfügen:", "Webhook festlegen", "w460 h130")
        if (ib.Result != "OK")
            return
        url := Trim(ib.Value)
        if !Webhook.Valid(url) {
            this.Result("✘   Das ist keine gültige Discord-Webhook-URL.", Theme.Red)
            return
        }
        Settings.Set("WebhookUrl", url)
        if !Settings.Num("WebhookOn") {
            Settings.Set("WebhookOn", 1)
            UI.PaintToggle("WebhookOn")
        }
        this.RefreshUrl()
        this.Result("✔   Webhook gespeichert.", Theme.Green)
        Logger.Add("Discord-Webhook gespeichert")
    }

    static Test() {
        if !Webhook.Valid(Settings.Get("WebhookUrl")) {
            this.Result("Bitte zuerst eine URL festlegen.", Theme.Muted)
            return
        }
        this.Result("Sende …", Theme.Muted)
        ok := Webhook.Send("Test – die Verbindung funktioniert!", true)
        if ok
            this.Result("✔   Test gesendet – schau in deinen Discord-Kanal.", Theme.Green)
        else
            this.Result("✘   Senden fehlgeschlagen – stimmt die URL?", Theme.Red)
    }

    static Clear() {
        Settings.Set("WebhookUrl", "")
        this.RefreshUrl()
        this.Result("Webhook entfernt.", Theme.Muted)
    }
}
