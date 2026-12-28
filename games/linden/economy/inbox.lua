local Conditions = require("games.linden.economy.conditions")
local Money = require("games.linden.economy.money")
local Needs = require("games.linden.economy.needs")
local Places = require("games.linden.economy.places")
local Record = require("games.linden.economy.record")
local notes = {
    hunger = {"Du hast Hunger", "I, dann B · Etwas essen"},
    thirst = {"Du hast Durst", "I, dann B · Etwas trinken"},
    sober = {"Wirkung abgeklungen", "Der Rausch ist vorbei."},
    limit = {"Grundgehalt ausstehend", "Schaffe Platz auf dem Bankkonto."},
}
local warnings = {
    criticalhunger = "Du wirst bald bewusstlos. Iss etwas!",
    criticalthirst = "Du wirst bald bewusstlos. Trink etwas!",
    danger = "Starker Rausch. Du wirst gleich bewusstlos!",
}

-- Accept only owner replies. A receipt invalidates the displayed balance without sending anyone else's bag.
return function(inbox, data)
    if data:sub(1, 11) == "conditions " then return Conditions.read(inbox, data) end
    local revision = data:match("^keys (%d+)$")
    if revision and #revision <= 12 and revision == tostring(tonumber(revision)) then
        inbox.keyRevision = tonumber(revision)
        return
    end
    local status, site, code = data:match("^state (%a+) ([%a%-]+) (%S+)$")
    if status then
        local state = Record.decode(code)
        if not state or site ~= "-" and type(Places[site]) ~= "table" then return end
        Conditions.sync(inbox, state)
        inbox.economy = {status = status, here = site, state = state, at = clock.now()}
        inbox.keyRevision = next(state.quick) and state.revision
        if inbox.shortcut and inbox.shortcut.pending then
            inbox.shortcut = {index = inbox.shortcut.index, at = clock.now(), status = status, state = state}
        end
        if status == "used" and state.risk == 0 and Needs.percent(state, "hunger") < Needs.critical
            and Needs.percent(state, "thirst") < Needs.critical then inbox.warning = nil end
        if status == "danger" then inbox.warning = {text = warnings.danger, untilTime = clock.now() + state.risk} end
        return
    end
    if data == "busy" then
        inbox.economy = {status = "busy"}
        if inbox.shortcut and inbox.shortcut.pending then
            inbox.shortcut.pending, inbox.shortcut.status = nil, "busy"
        end
        return
    end
    local seconds = tonumber(data:match("^sleep (%d+)$"))
    if seconds and seconds > 0 and seconds <= Needs.recovery then
        inbox.paused, inbox.warning = clock.now() + seconds, nil
        inbox.economy, inbox.conditions, inbox.keyRevision, inbox.shortcut = nil, nil, nil, nil
        return
    end
    if data == "wake" then
        inbox.paused, inbox.conditions = nil, nil
        inbox.warning = {text = "Du bist wieder bei Bewusstsein.", untilTime = clock.now() + 4}
        return
    end
    local pay = Money.read(data:match("^salary (%d+)$"))
    if pay then
        inbox.credit = {kind = "salary", amount = pay}
        return inbox:notify("Grundgehalt", Money.format(pay) .. " aufs Konto", "home")
    end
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
    inbox:notify(kind == "cash" and "Bargeld erhalten" or "Überweisung erhalten",
        Money.format(cents) .. " von " .. (sender and sender.name or number), "home")
end
