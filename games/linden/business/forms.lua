local Money = require("games.linden.economy.money")
local Goods = require("games.linden.economy.goods")
local Bags = require("games.linden.economy.bags")
local Rules = require("games.linden.business.rules")
local Forms = {}
local titles = {
    found = "Firma gründen", deposit = "Einzahlen", withdraw = "Auszahlen", bill = "Rechnung stellen",
    store = "Einlagern", take = "Entnehmen", hire = "Vertrag anbieten", buy = "Bestellen", sell = "Anbieten",
}

local function assignment(d, form)
    if form.slot == 0 then return "Ich selbst" end
    local job = d.state.firm.staff[form.slot]
    return job.name .. "   ·   " .. Money.format(job.wage) .. " Lohn"
end

local function field(d, form, key, label)
    form.focus = form.focus or key
    d.field = form.focus
    local row = d:row(key, label, "", form[key] or "", function() form.focus = key end)
    row.input, row.focused = true, form.focus == key
end

function Forms.form(d, form)
    local verb = form.verb
    d.title = titles[verb]
    d.detail = form.number and (form.person .. "   ·   " .. form.number) or "Angaben vor der Bestätigung prüfen"
    if verb == "found" or verb == "bill" then
        field(d, form, "text", verb == "found" and "Firmenname" or "Leistung")
    elseif verb == "hire" then
        local role = Rules.roles[form.role]
        d:row("role", "Tätigkeit", role, "Wechseln", function()
            form.role = form.role == "sell" and "buy" or "sell"
        end)
    elseif form.good then
        local row = d:row("count", Goods[form.good].name, "Stückzahl", tostring(form.count))
        row.counter = true
        d.keys.minus = function() form.count = math.max(1, form.count - 1) end
        d.keys.plus = function() form.count = math.min(Bags.stack, form.count + 1) end
        if Rules.roles[verb] then
            d:row("worker", "Übergabe durch", assignment(d, form), "Auswählen", function() d:open("workers", form) end)
        end
    end
    if verb ~= "found" and verb ~= "store" and verb ~= "take" then
        field(d, form, "amount", verb == "hire" and "Lohn je Übergabe in EUR" or "Gesamtbetrag in EUR")
    end
    if d.field == "text" then d.hint = "2 bis 28 Zeichen. Eingabe zum Fortfahren."
    elseif d.field then d.hint = "Betrag eintippen, zum Beispiel 12,50. Eingabe zum Prüfen." end
    d:button("next", "Prüfen", function() Forms.next(d, form) end)
end

function Forms.workers(d, form)
    d.title, d.detail = "Übergabe durch", Rules.roles[form.verb] .. "   ·   Nur online verfügbare Personen"
    local function choose(slot) form.slot, d.page, d.hud.scroll = slot, d.page.parent, 0 end
    d:row("worker 0", "Ich selbst", "Als Firmenleitung vor Ort übergeben", "Ohne Lohn", function() choose(0) end)
    for slot = 1, Rules.team do
        local job = d.state.firm.staff[slot]
        if job and job.online and job.role == form.verb then
            d:row("worker " .. slot, job.name, "Lohn pro Übergabe", Money.format(job.wage), function() choose(slot) end)
        end
    end
end

local function review(d, form, cents)
    local verb = form.verb
    local r = {title = titles[verb], confirm = titles[verb], rows = {}, command = verb, tab = "overview"}
    local function argument(value) r.command = r.command .. " " .. value end
    local function add(label, value, price) r.rows[#r.rows+1] = {label, value, price} end
    r.detail = form.person and (form.person .. "   ·   " .. form.number) or "Bitte bestätigen"
    if form.number then argument(form.number) r.tab = "orders" end
    if verb == "found" then
        argument(form.text)
        add("Firmenname", form.text)
        add("Neues Firmenkonto", "Startguthaben", Money.format(0))
    elseif verb == "hire" then
        argument(form.role)
        add("Arbeitsvertrag", Rules.roles[form.role])
        add("Zahlung bei erfolgreicher Übergabe", "Vereinbarter Lohn", Money.format(cents))
        add("Bei einer Vertragsänderung", "Bisherige Einsätze werden storniert.")
    elseif verb == "bill" then
        add("Leistung", form.text, Money.format(cents))
        add("Zahlung erst nach Zustimmung", "Privates Bankkonto an Firmenkonto")
    elseif form.good then
        argument(form.good)
        argument(form.count)
        add("Ware", form.count .. " × " .. Goods[form.good].name)
        if cents then
            add("Gesamtpreis", verb == "buy" and "Firma bezahlt" or "Firma erhält", Money.format(cents))
            add("Übergabe durch", assignment(d, form))
        else
            r.tab = "goods"
            add("Ziel", verb == "store" and "Warenlager" or "Hosentaschen oder Rucksack")
        end
    else
        r.tab = "bank"
        add("Vom Konto", verb == "deposit" and "Privates Bankkonto" or "Firmenkonto")
        add("Auf das Konto", verb == "deposit" and "Firmenkonto" or "Privates Bankkonto", Money.format(cents))
    end
    if cents then argument(cents) end
    if verb == "bill" then argument(form.text) end
    if Rules.roles[verb] then argument(form.slot) end
    return r
end

function Forms.next(d, form)
    local verb = form.verb
    if verb == "found" or verb == "bill" then
        if not Rules.title(form.text) then
            form.focus, d.note = "text", "2 bis 28 Zeichen, keine doppelten oder äußeren Leerzeichen."
            return
        end
        if verb == "bill" and form.focus == "text" and not form.amount then form.focus = "amount" return end
    end
    local cents = Money.parse(form.amount)
    if verb ~= "found" and verb ~= "store" and verb ~= "take" and not cents then
        form.focus, d.note = "amount", "Gib einen positiven Betrag mit höchstens zwei Nachkommastellen ein."
        return
    end
    d:open("review", review(d, form, cents))
end

return Forms
