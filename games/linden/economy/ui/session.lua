local notices = {
    changed = "Bestand geändert. Bitte erneut prüfen.",
    busy = "Gerade nicht möglich. Bitte kurz warten.",
    error = "Speichern fehlgeschlagen. Nichts gebucht.",
    invalid = "Ungültige Eingabe.", funds = "Guthaben reicht nicht.", limit = "Kontolimit erreicht.",
    unavailable = "Hier nicht erhältlich.", owned = "Gehört dir bereits.", far = "Geh näher an die Kasse oder den Automaten.",
    near = "Ihr braucht Sichtkontakt in der Nähe.", contact = "Dieser Kontakt ist nicht erreichbar.",
    missing = "Gegenstand oder Tasche fehlt.", full = "Zu schwer, Stapel oder Tasche voll.",
    duplicate = "Dort gibt es schon einen Stapel. Ziehe auf den gleichen Artikel.",
    legacy = "Altbestand · Bitte einzelne Stücke umpacken oder verbrauchen.",
    bound = "Schnellleiste gespeichert.", price = "Preis geändert. Bitte Einkauf neu prüfen.",
    active = "Warte, bis die Wirkung nachlässt.", satisfied = "Gerade kein Bedarf. Du behältst den Artikel.",
    paid = "Zahlung bestätigt.", moved = "Gegenstand umgepackt.", used = "Ein Stück verbraucht.",
    drawn = "Du hältst die Waffe in der Hand.", holstered = "Waffe weggesteckt.",
    bought = "Gekauft und verstaut.", sold = "Verkauft. Das Geld steckt in der Geldbörse.",
    danger = "Du wirst gleich bewusstlos. Halte an!",
}
local Session = {}

function Session:send(action)
    if self.pending or self.request then return end
    self.drag, self.menu = nil, nil
    self.request = self.state.revision .. " " .. action
    self.note = nil
end

local function apply(ui, answer)
    local status = answer.status
    ui.drag, ui.menu = nil, nil
    if answer.state then
        local first = not ui.state
        if ui.here ~= answer.here then
            ui.cart = {}
            ui:select(ui.tab)
        end
        ui.state, ui.here, ui.at = answer.state, answer.here, answer.at
        if first and ui.here ~= "-" then ui:select(4) end
    end
    if status == "bought" then ui.cart = {} end
    if status == "bought" or status == "paid" or status == "danger" or status == "changed" then
        ui:select(ui.tab)
    elseif ui.page.kind == "checkout" or ui.page.kind == "risk" then
        ui:back()
    end
    ui.note = notices[status]
end

-- A lost answer may trigger a fresh read, never another payment. Only one request can be pending.
function Session:sync(session)
    local inbox = session.inbox
    self.inbox = inbox
    if self.request then
        self.reading = self.request == "view"
        self.pending, self.reply, self.credit = clock.now(), inbox.economy, inbox.credit
        session:action("app econ " .. self.request)
        self.request = nil
    end
    if self.pending then
        if inbox.economy and inbox.economy ~= self.reply and not inbox.economy.key
            and (not self.reading or inbox.economy.status == "ready"
            or inbox.economy.status == "busy") then
            self.pending = nil
            apply(self, inbox.economy)
        elseif clock.now() - self.pending > 3 then
            self.pending, self.state, self.cart = nil, nil, {}
            self:select(1)
            self.note = "Keine Antwort. Bestand neu laden."
        end
    end
    if not self.pending and inbox.credit ~= self.credit then
        self:select(self.tab)
        self.request = "view"
    end
end

return Session
