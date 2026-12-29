local Money = require("games.linden.economy.money")
local Goods = require("games.linden.economy.goods")
local Rules = require("games.linden.business.rules")
local Pages = require("games.linden.business.book")

local function action(d, verb, label, detail, step, id)
    d:row(verb, label, detail, "Wählen", function()
        d:open(step, {verb = verb, good = id, count = 1, role = "sell", slot = 0})
    end)
end

local function endContract(d, verb, label, person, tab, detail)
    d:open("review", {
        title = label, detail = detail, rows = {{"Vertrag", person}}, danger = true,
        command = verb, confirm = label, tab = tab,
    })
end

function Pages.overview(d)
    local firm, job = d.state.firm, d.state.job
    if job then
        d.title, d.detail = job.name, "Dein Arbeitsvertrag"
        d:row("role", Rules.roles[job.role], "Vereinbarter Lohn pro Übergabe", Money.format(job.wage))
        d:row("assignments", "Aufträge ansehen", "Trefft euch persönlich zur Übergabe.", "Öffnen",
            function() d:tab("orders") end)
        d:row("resign", "Kündigen", "Beendet auch deine offenen Einsätze.", "Prüfen", function()
            endContract(d, "resign", "Kündigen", job.name, "overview", "Alle offenen Einsätze werden storniert.")
        end)
    elseif not firm then
        d.title, d.detail = "Dein Unternehmen", "Gründe einen Betrieb oder nimm einen Arbeitsvertrag an."
        action(d, "found", "Firma gründen", "Mit eigenem Firmenkonto und Warenlager", "form")
        d:row("inbox", "Auftragsbuch", "Verträge, Warenangebote und Rechnungen", #d.state.orders .. " offen",
            function() d:tab("orders") end)
        d.hint = "Tauscht zuerst über Kontakte eure Nummern."
    else
        d.title, d.detail = "Geschäfte", "Wähle die Leistung und einen bestätigten Kontakt."
        action(d, "sell", "Waren anbieten", "Aus dem Lager an eine Person verkaufen", "goods")
        action(d, "buy", "Waren bestellen", "Bei einer Person für das Lager einkaufen", "goods")
        action(d, "bill", "Rechnung stellen", "Eine Dienstleistung abrechnen", "contacts")
        local empty = #d.state.orders == 0 and not next(firm.staff) and firm.bank == 0
        for _, stock in pairs(firm.stock) do if stock.count > 0 then empty = false break end end
        if empty then
            d:row("close", "Firma auflösen", "Nur ohne Waren und offene Vorgänge", "Prüfen", function()
                endContract(d, "close", "Firma auflösen", firm.name, "overview", "Die Firma wird aus dem Register gelöscht.")
            end)
        end
        d.hint = "Kaufpreis und Lohn werden erst bei der Übergabe gebucht."
    end
end

function Pages.bank(d)
    local firm = d.state.firm
    d.title, d.detail = "Firmenkonto", "Privates Bankkonto   " .. Money.format(d.state.bank)
    d:row("balance", "Guthaben", Money.format(firm.held) .. " für Aufträge reserviert", Money.format(firm.bank))
    action(d, "deposit", "Einzahlen", "Vom privaten Bankkonto aufs Firmenkonto", "form")
    action(d, "withdraw", "Auszahlen", Money.format(firm.bank - firm.held) .. " frei verfügbar", "form")
end

function Pages.team(d)
    local firm = d.state.firm
    d.title, d.detail = "Team", "Ein neuer Vertrag ändert Rolle und Lohn erst nach Annahme."
    action(d, "hire", "Vertrag anbieten", "Einstellen oder Konditionen neu vereinbaren", "contacts")
    for slot = 1, Rules.team do
        local job = firm.staff[slot]
        if job then
            local label = (job.online and "Online" or "Offline") .. "   ·   " .. Rules.roles[job.role]
            d:row("staff " .. slot, job.name, label .. "   ·   " .. Money.format(job.wage), "Beenden", function()
                endContract(d, "fire " .. slot, "Vertrag beenden", job.name, "team", "Die offenen Einsätze dieser Person entfallen.")
            end)
        end
    end
    d.hint = "Lohn pro erfolgreicher Übergabe. Das Konto verwaltet nur die Leitung."
end

function Pages.contacts(d, form, inbox)
    d.title, d.detail = "Kontakt wählen", "Nur bestätigte Kontakte, die gerade online sind."
    for _, contact in ipairs(inbox.order) do
        if contact.slot then
            d:row("contact " .. contact.number, contact.name, "Telefon " .. contact.number, "Auswählen", function()
                form.person, form.number, form.slot = contact.name, contact.number, 0
                d:open("form", form)
            end)
        end
    end
    d.hint = "Neue Kontakte über P und Nummer anbieten hinzufügen."
end

function Pages.goods(d, form)
    d.title = form and (form.verb == "buy" and "Waren bestellen" or "Waren anbieten") or "Warenlager"
    d.detail = "Freier Bestand nach Reservierungen   ·   Maximal " .. Rules.capacity .. " pro Artikel"
    for _, id in ipairs(Rules.goods) do
        local row = d.state.firm.stock[id]
        local free = row.count - row.sell
        local detail = ("%d im Lager   ·   %d bestellt   ·   %d dabei"):format(row.count, row.buy, row.carried)
        if not form or form.verb == "buy" or free > 0 then
            d:row("good " .. id, Goods[id].name, detail, free .. " frei", function()
                if form then form.good = id d:open("contacts", form) else d:open("item", id) end
            end)
        end
    end
    d.hint = "Einlagern und Entnehmen unter Lager. Pro Vorgang bis zu acht Stück."
end

function Pages.item(d, id)
    local row = d.state.firm.stock[id]
    d.title = Goods[id].name
    d.detail = ("%d im Lager   ·   %d zugesagt   ·   %d bestellt"):format(row.count, row.sell, row.buy)
    if row.carried > 0 then action(d, "store", "Einlagern", row.carried .. " dabei", "form", id) end
    if row.count > row.sell then
        action(d, "take", "Entnehmen", "In Hosentaschen oder Rucksack", "form", id)
        action(d, "sell", "Anbieten", "Aus dem Bestand verkaufen", "contacts", id)
    end
    action(d, "buy", "Bestellen", "Bei einem Kontakt einkaufen", "contacts", id)
    d.hint = "Nur mitgeführte Waren lassen sich einlagern."
end

return Pages
