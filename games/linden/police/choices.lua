-- The rows of the police menu. Each one has a text and either a message for the server, a page to open, a name of a file to
-- show or a choice of the menu to switch. Rows without any of them are captions.
local Barriers = require("games.linden.police.barriers")
local Goods = require("games.linden.economy.goods")
local Hookline = require("games.linden.ownership.impound")
local Impound = require("games.linden.police.impound")
local Money = require("games.linden.economy.money")
local Own = require("games.linden.jobs.own")
local Registration = require("games.linden.vehicles.registration")
local Restraint = require("games.linden.police.restraint")
local Surroundings = require("games.linden.police.surroundings")
local Choices = {}

local function about(list, view, person)
    local state, id = person.state, person.id
    local function add(text, send, more)
        local row = more or {}
        row.text, row.send = text, send and send .. " " .. id .. (row.value or "")
        list[#list + 1] = row
    end
    local card, bags = view.inbox.police:about(id)
    local arrest = Own.may(view, "arrest")
    add(card and card.name or "Person vor dir", nil, {caption = true, card = card})
    if state.ragdoll and Own.base(view) == 1 then add("Erste Hilfe leisten", "aid") end
    if not arrest then return end
    if state.car then
        add("Aus dem Auto holen", "unload")
        add("Ausweis prüfen", "papers")
    else
        if state.cuffs then
            add("Handschellen abnehmen", "cuff", {value = " 0"})
            add(state.cuffs == 1 and "Hände auf den Rücken" or "Hände nach vorne", "cuff", {value = state.cuffs == 1 and " 2" or " 1"})
        else
            add("Handschellen, Hände auf dem Rücken", "cuff", {value = " 2"})
            add("Handschellen, Hände vorne", "cuff", {value = " 1"})
        end
        add(state.monitor and "Fußfessel einstellen" or "Elektronische Fußfessel", nil, {page = "tag"})
        add("Ausweis prüfen", "papers")
        if state.cuffs or state.ragdoll then add(bags and "Nochmals durchsuchen" or "Durchsuchen", "search", {page = "bags"}) end
        if state.cuffs then add("Ins Auto setzen", "load") end
    end
    if not card then return end
    if Own.may(view, "apps") then add("Akte öffnen", nil, {file = {name = "person", number = card.number}}) end
    if Own.may(view, "ticket") then
        add("Bescheid ausstellen", nil, {file = {name = "ticket", person = {number = card.number, name = card.name}}})
    end
end

function Choices.main(view, person)
    local list = {}
    if person then about(list, view, person) end
    local found = Own.may(view, "arrest") and Surroundings.found(view)
    if found then
        list[#list + 1] = {text = "Spur am Boden", caption = true}
        list[#list + 1] = {text = found.kind == "casing" and "Patronenhülse sichern" or "Blutspur sichern", send = "collect"}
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

local places = {pocket = "Hosentaschen", back = "Am Rücken", hip = "An der Hüfte", hand = "In der Hand"}

-- A whole bag goes with everything that follows one step deeper. Loose things go by the sort.
local function found(rows, i, id)
    local row, inner = rows[i], rows[i + 1]
    local whole = Goods[row.good].rank
    local full = whole and inner and inner.depth > row.depth
    return {text = ("    "):rep(row.depth) .. (row.count > 1 and row.count .. " × " or "") .. Goods[row.good].name .. (full and " samt Inhalt" or ""),
            note = row.serials ~= "" and row.serials or places[row.place] or "",
            send = ("seize %d %s%s"):format(id, row.bag, whole and "" or " " .. row.good)}
end

-- What the person carries. Choosing a row takes it away from them.
function Choices.bags(view, person)
    local list = {{text = "Durchsuchung  ·  Enter stellt sicher", caption = true}}
    local _, bags = view.inbox.police:about(person.id)
    if not bags then
        list[1].text = "Durchsuchung"
    else
        if bags.cash > 0 then
            list[2] = {text = "Bargeld", note = Money.format(bags.cash), send = "seize " .. person.id .. " cash"}
        end
        for i = 1, #bags.rows do list[#list + 1] = found(bags.rows, i, person.id) end
        if #list == 1 then list[2] = {text = "Nichts dabei", caption = true} end
    end
    list[#list + 1] = {text = "Zurück", page = "main"}
    return list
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
