-- What the server told about selling a car. `sale` is the own open offer, `bid` is what somebody else offers, with
-- everything the buyer should know about the car.
local Condition = require("games.linden.replication.condition")
local Money = require("games.linden.economy.money")
local Wire = require("games.linden.records.wire")
local models = require("games.linden.vehicles.catalog")
local actions = {}

local endings = {
    timeout = "Das Angebot ist abgelaufen.", cancelled = "Das Angebot wurde zurückgezogen.", declined = "Das Angebot wurde abgelehnt.",
    offline = "Die Gegenseite ist nicht erreichbar.", changed = "Der Wagen ist nicht mehr wie gezeigt.",
}

local function price(cents)
    return cents == 0 and "geschenkt" or Money.format(cents)
end

-- The server only tells the number. The name comes from the own contacts.
local function called(inbox, number)
    local contact = inbox.contacts[number]
    return contact and contact.name or number
end

function actions.open(cars, detail, inbox)
    local cents, number, plate = unpack(Wire.split(detail, "\t"))
    cars.sale = {cents = tonumber(cents), name = called(inbox, number), plate = plate}
end

function actions.bid(cars, detail, inbox)
    local id, cents, number, plate, kind, garage, condition, doors, code = unpack(Wire.split(detail, "\t"))
    local value = Condition.read(condition, 1)
    cars.bid = {id = id, cents = tonumber(cents), name = called(inbox, number), plate = plate, kind = tonumber(kind),
                spec = models[tonumber(kind)], garage = garage ~= "" and garage or nil, code = code, doors = tonumber(doors),
                state = {}}
    Condition.apply(cars.bid.state, value)
    inbox:notify(cars.bid.name, ("Bietet dir %s an · %s"):format(plate, price(cars.bid.cents)), "cars")
end

-- `side` is "sale" or "bid", since one person may have both at once.
function actions.over(cars, detail, inbox)
    local side, reason = detail:match("^(%l+) (%l+)$")
    local offer = cars[side]
    cars[side] = nil
    if offer then inbox:notify(offer.plate, endings[reason] or endings.offline, "cars") end
end

function actions.sold(cars, detail, inbox)
    local plate, number = unpack(Wire.split(detail, "\t"))
    cars.sale = nil
    inbox:notify("Wagen übergeben", ("%s gehört jetzt %s"):format(plate, called(inbox, number)), "cars")
end

-- A car on the road shows the way like one from the dealer. The list with the new car came first.
function actions.bought(cars, plate, inbox)
    local entry = cars:find(plate)
    cars.bid = nil
    if entry and entry.car then cars.handover = plate end
    inbox:notify("Der Wagen gehört dir", plate .. " · Alle alten Schlüssel sind weg", "cars")
end

function actions.refused(cars, reason)
    cars.reply = {reason = cars.reasons[reason] or cars.reasons.invalid, at = clock.now()}
end

return function(inbox, data)
    local verb, detail = data:match("^(%l+) (.*)$")
    if actions[verb] then actions[verb](inbox.cars, detail, inbox) end
end
