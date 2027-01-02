-- The catalogue of the police: name, fine in cents and custody in minutes. Tickets store the id, so ids stay as they are.
local Money = require("games.linden.economy.money")
local groups = {
    {"Verkehr", {
        {"parken", "Falschparken", 3500, 0}, {"tempo", "Zu schnell gefahren", 9000, 0},
        {"rot", "Rote Ampel missachtet", 14000, 0}, {"rausch", "Fahren im Rausch", 45000, 5},
        {"gefahr", "Gefährliche Fahrweise", 60000, 5}, {"flucht", "Unfallflucht", 75000, 10},
    }},
    {"Eigentum", {
        {"hausfrieden", "Hausfriedensbruch", 20000, 5}, {"schaden", "Sachbeschädigung", 30000, 5},
        {"diebstahl", "Diebstahl", 40000, 10}, {"autodiebstahl", "Autodiebstahl", 80000, 15},
        {"betrug", "Betrug", 70000, 10}, {"raub", "Raub", 150000, 25},
    }},
    {"Personen", {
        {"beleidigung", "Beleidigung", 10000, 0}, {"noetigung", "Nötigung", 40000, 10},
        {"koerper", "Körperverletzung", 70000, 15}, {"schwer", "Schwere Körperverletzung", 140000, 25},
        {"geisel", "Freiheitsberaubung", 180000, 30}, {"toetung", "Versuchte Tötung", 300000, 45},
    }},
    {"Ordnung", {
        {"verwarnung", "Verwarnung", 0, 0}, {"ruhe", "Ruhestörung", 5000, 0},
        {"widerstand", "Widerstand", 50000, 10}, {"waffe", "Waffe offen geführt", 60000, 10},
        {"notruf", "Notruf missbraucht", 25000, 0}, {"drogen", "Handel mit Drogen", 120000, 20},
    }},
}
local Offences = {groups = {}, byID = {}, most = 9, custody = 120, discounts = {0, 25, 50, 75}}

for _, group in ipairs(groups) do
    local list = {}
    for i, entry in ipairs(group[2]) do
        list[i] = {id = entry[1], name = entry[2], cents = entry[3], minutes = entry[4]}
        Offences.byID[entry[1]] = list[i]
    end
    Offences.groups[#Offences.groups + 1] = {name = group[1], list = list}
end

-- Read "tempo:2,rot:1". Returns the counts by id, or nothing if a single part is wrong.
function Offences.read(text)
    local counts = {}
    for part in (text .. ","):gmatch("([^,]*),") do
        local id, count = part:match("^(%l+):([1-9])$")
        if not id or not Offences.byID[id] or counts[id] then return end
        counts[id] = tonumber(count)
    end
    return counts
end

local function each(counts, visit)
    for _, group in ipairs(Offences.groups) do
        for _, offence in ipairs(group.list) do
            if (counts[offence.id] or 0) > 0 then visit(offence, counts[offence.id]) end
        end
    end
end

function Offences.write(counts)
    local parts = {}
    each(counts, function(offence, count) parts[#parts + 1] = offence.id .. ":" .. count end)
    return table.concat(parts, ",")
end

-- The sum in cents and minutes. A discount in percent only lowers the fine. It is never more than an account can hold, or
-- nobody could pay it.
function Offences.total(counts, discount)
    local cents, minutes = 0, 0
    each(counts, function(offence, count)
        cents, minutes = cents + offence.cents * count, minutes + offence.minutes * count
    end)
    return math.min(Money.limit, math.floor(cents * (100 - (discount or 0)) / 100)), math.min(Offences.custody, minutes)
end

function Offences.describe(text)
    local parts = {}
    each(Offences.read(text) or {}, function(offence, count)
        parts[#parts + 1] = (count > 1 and count .. "x " or "") .. offence.name
    end)
    return table.concat(parts, ", ")
end

return Offences
