-- The amounts that the project lead sets in the game, all in one list. Each one names the table and the field where the
-- game reads it, so a new value counts everywhere at once. Both ends start with the same amounts, and a client takes
-- over those of its server. Money is in cents.
local Errands = require("games.linden.errands.terms")
local Impound = require("games.linden.ownership.impound")
local Money = require("games.linden.economy.money")
local Offences = require("games.linden.records.offences")
local Phones = require("games.linden.payphone.terms")
local Rent = require("games.linden.tenancy.rent")
local Tax = require("games.linden.treasury.tax")
local Transfer = require("games.linden.berth.transfer")
local Rates = {list = {}, byID = {}, leap = 2}

local function add(group, id, title, place, field, least, most, unit)
    local rate = {group = group, id = id, title = title, place = place, field = field, least = least, most = most,
                  unit = unit or "cents", default = place[field]}
    assert(rate.default >= least and rate.default <= most and not Rates.byID[id], id)
    Rates.list[#Rates.list + 1], Rates.byID[id] = rate, rate
end

add("Einkommen", "basic", "Grundgehalt je halbe Stunde", Money, "salary", 100, 100000)
add("Einkommen", "welcome.cash", "Startgeld neuer Figuren, bar", Money, "cash", 0, 1000000)
add("Einkommen", "welcome.bank", "Startgeld neuer Figuren, Konto", Money, "bank", 0, 5000000)
add("Einkommen", "parcel", "Lohn je Paket", Errands, "pay", 100, 100000)
add("Einkommen", "parcels", "Pakete je halbe Stunde", Errands, "most", 1, 9, "count")
add("Stadt", "minimum", "Mindestlohn bei leerer Stadtkasse", Tax, "minimum", 0, 1000000)
add("Stadt", "tax", "Abgabe auf Verkäufe von Betrieben", Tax, "sales", 0, 50, "percent")
add("Stadt", "phone", "Anruf aus der Telefonzelle", Phones, "price", 0, 10000)
add("Stadt", "haul.base", "Überführung, Grundpreis", Transfer.fee, "base", 0, 100000)
add("Stadt", "haul.far", "Überführung, je Kilometer", Transfer.fee, "kilometre", 0, 50000)
add("Stadt", "haul.ferry", "Überführung, Fähre", Transfer.fee, "ferry", 0, 100000)
add("Miete für 30 Tage", "rent.basic", "Grundbetrag je Vertrag", Rent, "basic", 0, 100000)
for _, entry in ipairs({{"slum", "Einfachst"}, {"arm", "Einfach"}, {"mittel", "Solide"}, {"gehoben", "Gehoben"}, {"reich", "Luxus"},
    {"garage", "Garage"}, {"container", "Container"}}) do
    add("Miete für 30 Tage", "rent." .. entry[1], entry[2] .. ", je Quadratmeter", Rent, entry[1], 0, 10000)
end
for _, reason in ipairs(Impound.reasons) do
    add("Abschlepphof", "tow." .. reason.id, reason.name, reason, "fee", 0, 200000)
end
for _, group in ipairs(Offences.groups) do
    for _, offence in ipairs(group.list) do
        add("Bußgeld " .. group.name, "fine." .. offence.id, offence.name, offence, "cents", 0, 2000000)
    end
end

function Rates.value(rate)
    return rate.place[rate.field]
end

function Rates.valid(rate, value)
    return type(value) == "number" and value % 1 == 0 and value >= rate.least and value <= rate.most
end

-- Returns whether the game knows this rate and accepts the value.
function Rates.apply(id, value)
    local rate = Rates.byID[id]
    if not rate or not Rates.valid(rate, value) then return false end
    rate.place[rate.field] = value
    return true
end

function Rates.reset()
    for _, rate in ipairs(Rates.list) do rate.place[rate.field] = rate.default end
end

-- More than double or less than half asks for a second confirmation.
function Rates.far(before, after)
    return after > before * Rates.leap or after * Rates.leap < before
end

return Rates
