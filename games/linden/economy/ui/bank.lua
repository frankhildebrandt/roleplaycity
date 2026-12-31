local Money = require("games.linden.economy.money")
local Places = require("games.linden.economy.places")
local Phonebook = require("games.linden.social.phonebook")
local Bank = {}
local verbs = {
    give = {name = "Bargeld geben", source = "cash", detail = "An einen Kontakt in deiner Nähe"},
    wire = {name = "Überweisen", source = "bank", detail = "Von überall an einen erreichbaren Kontakt"},
    deposit = {name = "Einzahlen", source = "cash", detail = "Aus der Geldbörse aufs Konto"},
    withdraw = {name = "Abheben", source = "bank", detail = "Vom Konto in die Geldbörse"},
}

function Bank.locations(ui)
    ui.title, ui.hint = "Bankservice", "Tab öffnet die Karte nach dem Schließen des Inventars."
    for _, site in ipairs(Places) do
        if site.bank then
            ui:add(site.name, site.label, "Info", function() ui:open("guide", site.id) end)
        end
    end
end

function Bank.wallet(ui)
    ui.title, ui.hint = "Geldbörse", "Bargeld bekommst du am Automaten und bei Korn & Koje."
    for _, action in ipairs({"give", "deposit", "withdraw", "wire"}) do
        local verb = verbs[action]
        local enabled = action == "give" or action == "wire" or Places.bank(ui.here)
        ui:add(verb.name, verb.detail, enabled and "Wählen" or "Standorte", function()
            if not enabled then return ui:open("locations") end
            ui.verb, ui.recipient, ui.amount = action, nil, ""
            ui:open((action == "give" or action == "wire") and "contacts" or "amount")
        end)
    end
end

function Bank.contacts(ui)
    ui.title = "Empfänger"
    ui.hint = "Nummern über P und Kontakte tauschen."
    for _, contact in ipairs(Phonebook.sorted(ui.inbox)) do
        if contact.slot and not contact.blocked then
            ui:add(contact.name, "Telefon " .. contact.number, "Auswählen", function()
                ui.recipient, ui.amount = contact, ""
                ui:open("amount")
            end)
        end
    end
    if #ui.rows == 0 then ui:add("Keine Kontakte online", "Tauscht zuerst vor Ort eure Nummern.") end
end

function Bank.type(ui)
    local text = ui.amount
    if input.pressed(key.backspace) or input.repeated(key.backspace) then text = text:sub(1, -2) end
    while true do
        local code = input.codepoint()
        if code == 0 then break end
        if not input.command() and #text < 10 then
            if code == 44 or code == 46 then
                text = (text == "" and "0" or text) .. ","
            elseif code >= 32 and code <= 126 then
                text = text .. string.char(code)
            elseif code > 126 then
                text = text .. "?"
            end
        end
    end
    if text ~= ui.amount then ui.amount, ui.note = text, nil end
end

local function payment(ui, review)
    local contact, verb = ui.recipient, verbs[ui.verb]
    ui.title = verb.name
    local cents = Money.parse(ui.amount)
    if contact then
        ui:add("An " .. contact.name, "Telefon " .. contact.number)
        if not contact.slot or ui.inbox.contacts[contact.number] ~= contact then
            ui.hint = "Der Kontakt ist nicht mehr erreichbar."
            return
        end
    end
    local available = ui.state[verb.source]
    local source = verb.source == "cash" and "Geldbörse" or "Bankkonto"
    ui:add(source, "Verfügbar", Money.format(available))
    if review then
        if not cents or cents > available then
            ui.hint = "Bestand geändert. Bitte erneut prüfen."
            return
        end
        ui:add("Betrag", verb.detail, Money.format(cents))
        ui:add("Danach", source, Money.format(available - cents))
        ui.hint = "Prüfe Betrag und Ziel vor der Bestätigung."
        ui.primary = "Bestätigen"
        ui.confirm = function()
            local number = contact and " " .. contact.number or ""
            ui:send(ui.verb .. number .. " " .. cents)
        end
    else
        local cursor = clock.now() % 1 < 0.6 and "|" or ""
        ui:add("Betrag in EUR", "Über die Tastatur eingeben", ui.amount .. cursor)
        if not cents then
            ui.hint = "Positiven Betrag eingeben, z. B. 12,50."
        elseif cents > available then
            ui.hint = "Dafür reicht das Guthaben nicht."
        else
            ui.hint = "Weiter zur Prüfung · " .. Money.format(cents)
            ui.primary = "Prüfen"
            ui.confirm = function() ui:open("review") end
        end
    end
end

function Bank.amount(ui) payment(ui, false) end
function Bank.review(ui) payment(ui, true) end

return Bank
