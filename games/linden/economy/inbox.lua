local Business = require("games.linden.business.inbox")
local Conditions = require("games.linden.economy.conditions")
local Ledger = require("games.linden.economy.ledger")
local Money = require("games.linden.economy.money")
local Needs = require("games.linden.economy.needs")
local Places = require("games.linden.economy.places")
local Opened = require("games.linden.ground.opened")
local Record = require("games.linden.economy.record")
local texts = require("games.linden.economy.notices")
local notes = {
    hunger = {"Du hast Hunger", "Tab · Etwas essen"},
    thirst = {"Du hast Durst", "Tab · Etwas trinken"},
    sober = {"Wirkung abgeklungen", "Du bist wieder klar."},
    script = {"Rezept erhalten", "In einer Apotheke einlösen"},
    hands = {"Deine Hände sind voll", "Tab · Erst etwas ablegen oder einstecken"},
    limit = {"Grundgehalt ausstehend", "Schaffe Platz auf dem Bankkonto."},
}
local warnings = {
    criticalhunger = "Du wirst bald bewusstlos. Iss etwas!",
    criticalthirst = "Du wirst bald bewusstlos. Trink etwas!",
    danger = "Überdosis. Du wirst gleich bewusstlos!",
}

-- Accept only owner replies. A receipt invalidates the displayed balance without sending anyone else's bag.
return function(inbox, data)
    if data:sub(1, 11) == "conditions " then return Conditions.read(inbox, data) end
    local revision = data:match("^keys (%d+)$")
    if revision and #revision <= 12 and revision == tostring(tonumber(revision)) then
        inbox.keyRevision = tonumber(revision)
        return
    end
    local ended = texts[data:match("^meal (%a+)$")]
    if ended then
        inbox.aidNote = {text = ended, untilTime = clock.now() + 3}
        return
    end
    local index, reply = data:match("^key ([0-8]) (.+)$")
    index = tonumber(index)
    local pending = inbox.shortcut
    local matches = index and pending and pending.pending and (pending.index == index or pending.index == 0)
    local lifted = data:match("^lift (%a+)$")
    if lifted then return lifted ~= "lifted" and inbox:notify("Tasche", texts[lifted] or texts.busy, "home") end
    local opened = data:match("^ground (%S+)$")
    if opened then return Opened.receive(inbox, opened) end
    local status, site, code, ground = (reply or data):match("^state (%a+) ([%a%-]+) (%S+) (%S+)$")
    if status then
        local state = Record.decode(code)
        if not state or not Opened.read(state, ground) or site ~= "-" and type(Places[site]) ~= "table" then return end
        Conditions.sync(inbox, state)
        Ledger.sync(inbox, state)
        inbox.economy = {status = status, here = site, state = state, at = clock.now(), key = index}
        inbox.keyRevision = next(state.quick) and state.revision
        if matches then
            inbox.shortcut = {index = index, at = clock.now(), status = status, state = state}
        end
        if status == "used" and state.risk == 0 and Needs.percent(state, "hunger") < Needs.critical
            and Needs.percent(state, "thirst") < Needs.critical then inbox.warning = nil end
        if status == "danger" then inbox.warning = {text = warnings.danger, untilTime = clock.now() + state.risk} end
        return
    end
    if (reply or data) == "busy" then
        inbox.economy = {status = "busy", key = index}
        if matches then pending.pending, pending.status = nil, "busy" end
        return
    end
    -- With the clinic on duty a second number tells when getting up alone becomes possible, or that nobody will.
    local seconds, patience = data:match("^sleep (%d+) ?(%w*)$")
    local doomed = patience == "doomed"
    seconds, patience = tonumber(seconds), tonumber(patience)
    if seconds and seconds > 0 and seconds <= Needs.rescue and (patience or 0) <= Needs.recovery then
        if inbox.admin then inbox.admin.mode = "off" end
        inbox.paused, inbox.warning = clock.now() + seconds, nil
        inbox.rise, inbox.doomed = patience and clock.now() + patience, doomed or nil
        -- Somebody who already helps goes on, the own work is over.
        if inbox.aid and not inbox.aid.patient then inbox.aid = nil end
        inbox.economy, inbox.conditions, inbox.keyRevision, inbox.shortcut = nil, nil, nil, nil
        return
    end
    if data == "wake" then
        inbox.paused, inbox.conditions, inbox.rise, inbox.doomed, inbox.ending = nil, nil, nil, nil, nil
        inbox.warning = {text = "Du bist wieder bei Bewusstsein.", untilTime = clock.now() + 4}
        return
    end
    local basic, wage = data:match("^salary (%d+) (%d+)$")
    basic, wage = Money.read(basic), Money.read(wage) or 0
    if basic then
        inbox.credit = {kind = "salary", amount = basic + wage}
        Ledger.credit(inbox, "Grundgehalt", basic)
        if wage == 0 then return inbox:notify("Grundgehalt", Money.format(basic) .. " aufs Konto", "bank") end
        Ledger.credit(inbox, "Lohn für den Dienst", wage)
        return inbox:notify("Gehalt", ("%s aufs Konto, davon %s für den Dienst"):format(Money.format(basic + wage), Money.format(wage)), "bank")
    end
    if Business.till(inbox, data) or Business.paid(inbox, data) then return end
    local key = data:match("^note (%a+)$")
    if key then Conditions.note(inbox, key) end
    if warnings[key] then
        inbox.warning = {text = warnings[key], untilTime = clock.now() + Needs.delay}
        return
    end
    local note = notes[key]
    if note then return inbox:notify(note[1], note[2], "home") end
    local kind, amount, number = data:match("^credit (%a+) (%d+) (%d+)$")
    local cents = Money.read(amount)
    if not cents or (kind ~= "cash" and kind ~= "bank") then return end
    local sender = inbox.contacts[number]
    inbox.credit = {kind = kind, amount = cents, number = number}
    if kind == "bank" then Ledger.credit(inbox, sender and sender.name or number, cents) end
    inbox:notify(kind == "cash" and "Bargeld erhalten" or "Überweisung erhalten",
        Money.format(cents) .. " von " .. (sender and sender.name or number), "bank")
end
