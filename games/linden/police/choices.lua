-- The rows of the police menu. Each one has a text and either a message for the server, a page to open, a name of a file to
-- show or a choice of the menu to switch. "app" names the part of the server a message goes to if it is not the police, and
-- "close" ends the menu. An "urgent" row works while something else is going on. Rows without any of them are captions.
local Barriers = require("games.linden.police.barriers")
local Hookline = require("games.linden.ownership.impound")
local Impound = require("games.linden.police.impound")
local Money = require("games.linden.economy.money")
local Own = require("games.linden.jobs.own")
local Registration = require("games.linden.vehicles.registration")
local Restraint = require("games.linden.police.restraint")
local Robbery = require("games.linden.robbery.choices")
local Surroundings = require("games.linden.police.surroundings")
local found = require("games.linden.police.found")
local Choices = {loot = Robbery.loot}
local traces = {casing = "Patronenhülse sichern", blood = "Blutspur sichern", tie = "Fesselrest sichern"}

-- Whoever was tied by civilians is a victim. The police opens the tie or puts cuffs in its place.
local function about(list, view, person)
    local state, id = person.state, person.id
    local arrested = state.cuffs and not state.tie
    local function add(text, send, more)
        local row = more or {}
        row.text, row.send = text, send and send .. " " .. id .. (row.value or "")
        list[#list + 1] = row
    end
    local card, bags = view.inbox.police:about(id)
    local arrest = Own.may(view, "arrest")
    if not arrest then card = nil end
    local name = card and card.name or not arrest and Robbery.name(view, person)
    add(name or "Person vor dir", nil, {caption = true, card = card})
    if state.ragdoll and Own.base(view) == 1 then add("Erste Hilfe leisten", "aid") end
    if not arrest then return Robbery.person(list, view, person) end
    if state.car then
        add("Aus dem Auto holen", "unload")
        add("Ausweis prüfen", "papers")
    else
        if arrested then
            add("Handschellen abnehmen", "cuff", {value = " 0"})
            add(state.cuffs == 1 and "Hände auf den Rücken" or "Hände nach vorne", "cuff", {value = state.cuffs == 1 and " 2" or " 1"})
        else
            if state.tie then add("Fesseln durchtrennen", "cuff", {value = " 0"}) end
            add("Handschellen, Hände auf dem Rücken", "cuff", {value = " 2"})
            add("Handschellen, Hände vorne", "cuff", {value = " 1"})
        end
        add(state.monitor and "Fußfessel einstellen" or "Elektronische Fußfessel", nil, {page = "tag"})
        add("Ausweis prüfen", "papers")
        if arrested or state.ragdoll then add(bags and "Nochmals durchsuchen" or "Durchsuchen", "search", {page = "bags"}) end
        if arrested then add("Ins Auto setzen", "load") end
    end
    if not card then return end
    if Own.may(view, "apps") then add("Akte öffnen", nil, {file = {name = "person", number = card.number}}) end
    if Own.may(view, "ticket") then
        add("Bescheid ausstellen", nil, {file = {name = "ticket", person = {number = card.number, name = card.name}}})
    end
end

-- Off duty only the rows of a robbery are left, and without free hands only the own way out of one.
function Choices.main(view, person)
    local list = {}
    Robbery.own(list, view)
    if not Surroundings.free(view) then return list end
    if person and (Surroundings.ready(view) or Robbery.open(view, person)) then about(list, view, person) end
    local trace = Own.may(view, "arrest") and Surroundings.found(view)
    if trace then
        list[#list + 1] = {text = "Spur am Boden", caption = true}
        list[#list + 1] = {text = traces[trace.kind], send = "collect"}
    end
    local door, sealed = Surroundings.door(view)
    if door and Own.may(view, "arrest") then
        list[#list + 1] = {text = "Aufgebrochene Tür", caption = true}
        list[#list + 1] = sealed and {text = "Siegel entfernen", send = "unseal"} or {text = "Abschließen und versiegeln", send = "mend"}
    end
    if not Own.may(view, "tow") then return list end
    local car = Surroundings.car(view)
    if car then
        list[#list + 1] = {text = car.spec.name .. "  ·  " .. Registration.read(car), caption = true}
        list[#list + 1] = Impound.parked(car) and {text = "Aus dem Hof freigeben", send = "free"}
            or {text = "Abschleppen lassen", send = not car.plate and "tow" or nil, page = car.plate and "tow" or nil}
    end
    list[#list + 1] = {text = "Absperrung", caption = true}
    for kind, form in ipairs(Barriers) do list[#list + 1] = {text = form.name .. " aufstellen", send = "barrier " .. kind} end
    local barrier = Surroundings.barrier(view)
    if barrier then list[#list + 1] = {text = Barriers[barrier.kind].name .. " abbauen", send = "barrier 0"} end
    return list
end

-- What the person carries. Choosing a row takes it away from them.
function Choices.bags(view, person)
    local _, bags = view.inbox.police:about(person.id)
    return found(bags, "Enter stellt sicher", "seize " .. person.id)
end

-- The reason to have a private car towed sets the fee. The police may also keep the car until it agrees.
function Choices.tow(view, _, menu)
    local car = Surroundings.car(view)
    local private = car and car.plate
    local list = {{text = private and car.plate .. "  ·  Grund wählen" or "Hier steht kein Privatwagen", caption = true}}
    if private then
        list[2] = {text = "Bis zur Freigabe sperren", note = menu.keep and "Ja" or "Nein", switch = "keep"}
        for _, reason in ipairs(Hookline.reasons) do
            list[#list + 1] = {text = reason.name, note = Money.format(reason.fee), page = "main",
                               send = ("tow %s %d %s"):format(reason.id, menu.keep and 1 or 0, private)}
        end
    end
    list[#list + 1] = {text = "Zurück", page = "main"}
    return list
end

-- The radius around this very spot.
function Choices.tag(_, person)
    local list = {{text = "Fußfessel  ·  Umkreis um diesen Ort", caption = true}}
    for _, radius in ipairs(Restraint.radii) do
        list[#list + 1] = {text = radius .. " m", send = ("tag %d %d"):format(person.id, radius), page = "main"}
    end
    if person.state.monitor then
        list[#list + 1] = {text = "Fußfessel abnehmen", send = ("tag %d 0"):format(person.id), page = "main"}
    end
    list[#list + 1] = {text = "Zurück", page = "main"}
    return list
end

return Choices
