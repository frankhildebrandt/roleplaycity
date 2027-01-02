-- Append only, at the very end of this file. Saved profiles name every article and every bag by its place in this list, so
-- nothing may ever move to another one. The numbers from creations/numbers.lua belong to the project leadership.
local Extras = require("games.linden.creations.extras")
local Numbers = require("games.linden.creations.numbers")
local Goods = {
    {id = "water", name = "Mineralwasser", price = 125, grams = 520, h = 2, drink = 42},
    {id = "apple", name = "Apfel", price = 85, grams = 160, food = 12, drink = 5},
    {id = "bread", name = "Käsebrot", price = 325, grams = 220, w = 2, food = 30},
    {id = "pastry", name = "Croissant", price = 210, grams = 90, food = 18},
    {id = "coffee", name = "Cappuccino", price = 315, grams = 250, drink = 20},
    {id = "stew", name = "Küsteneintopf", price = 875, grams = 470, w = 2, food = 55, drink = 15},
    {id = "beer", name = "Kaigold · Pils", price = 390, grams = 490, h = 2,
     kind = "Alkohol", seconds = 120, speed = 3.25},
    {id = "spirit", name = "Roter Priel · Likör", price = 525, grams = 240, h = 2,
     kind = "Alkohol", seconds = 180, speed = 1.55},
    {id = "haze", name = "Hafennebel", price = 1400, grams = 40, stack = true,
     kind = "RP-Kraut", seconds = 150, speed = 2.4},
    {id = "spark", name = "Leuchtstaub", price = 2250, grams = 40, stack = true,
     kind = "RP-Pulver", seconds = 210, speed = 4.2},
    {id = "tide", name = "Mondflut", price = 1800, grams = 40, stack = true,
     kind = "RP-Pille", seconds = 180, speed = 1.55},
    {id = "moewenrot", name = "Pizza Möwenrot", price = 950, grams = 420, w = 2, food = 48},
    {id = "sturmflut", name = "Pizza Sturmflut", price = 1250, grams = 490, w = 2, food = 57},
    {id = "deichgruen", name = "Pizza Deichgrün", price = 1100, grams = 455, w = 2, food = 53},
    {id = "leuchtfeuer", name = "Pizza Leuchtfeuer", price = 1300, grams = 520, w = 2, food = 60},
}

for _, pack in ipairs(require("games.linden.economy.cigarettes")) do
    Goods[#Goods+1] = pack
end

for _, weapon in ipairs({
    {id = "knife", name = "Arbeitsmesser", price = 4900, grams = 240, w = 2, kind = "Waffe · Stich", sidearm = true},
    {id = "bat", name = "Baseballschläger", price = 6900, grams = 900, h = 2, kind = "Waffe · Schlag"},
    {id = "crowbar", name = "Brechstange", price = 3900, grams = 1700, h = 2, kind = "Waffe · Schlag"},
    {id = "pistol", name = "Pistole", price = 89000, grams = 820, w = 2, kind = "Schusswaffe", sidearm = true},
}) do
    Goods[#Goods+1] = weapon
end

for _, meal in ipairs({
    {id = "burger", name = "Hopper Classic", price = 690, grams = 260, w = 2, food = 44},
    {id = "fries", name = "Pommes", price = 320, grams = 150, food = 22},
    {id = "cola", name = "Cola", price = 290, grams = 420, drink = 32},
}) do
    Goods[#Goods+1] = meal
end

-- Anybody can put on a bandage, and salve speeds up the natural healing for a while.
for _, article in ipairs({
    {id = "bandage", name = "Verband", price = 1200, grams = 60, stack = true, kind = "Erste Hilfe",
     use = "Sich selbst verbinden"},
    {id = "salve", name = "Wundsalbe", price = 1150, grams = 80, stack = true, use = "Auf die Wunde auftragen",
     care = {times = 2, seconds = 120}},
}) do
    Goods[#Goods+1] = article
end

-- These seven bags hold their places. A later one from luggage.lua follows behind everything else.
local luggage = require("games.linden.economy.luggage")
for index = 1, 7 do
    Goods[#Goods+1] = luggage[index]
end

-- The defibrillator belongs to the clinic.
Goods[#Goods+1] = {
    id = "defi", name = "Defibrillator", price = 39000, grams = 1400, w = 2, kind = "Medizingerät · Klinikdienst",
    use = "An Bewusstlosen mit F",
}

-- Medicine from the pharmacies. New articles follow behind everything else.
for _, article in ipairs({
    -- "script" names the prescription that a pharmacy takes in for each package. The paper itself is worth nothing.
    {id = "tablets", name = "Schmerztabletten", price = 850, grams = 20, stack = true, use = "Einnehmen · 1 Packung",
     kind = "Leichtes Schmerzmittel", script = "painscript", care = {relief = 300, levels = 1}},
    {id = "antibiotic", name = "Antibiotikum", price = 1650, grams = 30, stack = true, use = "Einnehmen · 1 Packung",
     kind = "Auf Rezept · Statt Klinik", script = "germscript", care = {clears = true}},
    {id = "painscript", name = "Rezept Tabletten", price = 0, grams = 5, stack = true, paper = true,
     kind = "Für Schmerztabletten", use = "In der Apotheke einlösen"},
    {id = "germscript", name = "Rezept Antibiotikum", price = 0, grams = 5, stack = true, paper = true,
     kind = "Für ein Antibiotikum", use = "In der Apotheke einlösen"},
    -- Strong painkillers are fictional and intoxicate like the street drugs, whether somebody is hurt or not.
    {id = "seeruh", name = "Seeruh · Tropfen", price = 1450, grams = 40, stack = true, use = "Einnehmen · 1 Dosis",
     kind = "Mittleres Schmerzmittel", seconds = 180, speed = 4.2, script = "seeruhscript",
     care = {relief = 480, levels = 1, drug = true}},
    {id = "windstille", name = "Windstille · Tabletten", price = 2600, grams = 20, stack = true, use = "Einnehmen · 1 Dosis",
     kind = "Starkes Schmerzmittel", seconds = 240, speed = 3.25, script = "windstillescript",
     care = {relief = 360, levels = 2, drug = true}},
    {id = "tiefblau", name = "Tiefblau · Pflaster", price = 4200, grams = 10, stack = true, use = "Aufkleben · 1 Pflaster",
     kind = "Sehr starkes Schmerzmittel", seconds = 300, speed = 2.4, script = "tiefblauscript",
     care = {relief = 600, levels = 2, drug = true}},
    {id = "seeruhscript", name = "Rezept Seeruh", price = 0, grams = 5, stack = true, paper = true,
     kind = "Für Seeruh", use = "In der Apotheke einlösen"},
    {id = "windstillescript", name = "Rezept Windstille", price = 0, grams = 5, stack = true, paper = true,
     kind = "Für Windstille", use = "In der Apotheke einlösen"},
    {id = "tiefblauscript", name = "Rezept Tiefblau", price = 0, grams = 5, stack = true, paper = true,
     kind = "Für Tiefblau", use = "In der Apotheke einlösen"},
}) do
    Goods[#Goods+1] = article
end

-- The parcels of Bulkhead Freight.
Goods[#Goods+1] = luggage.parcel

-- What civilians tie somebody up with, see robbery/ties.lua.
for _, article in ipairs({
    {id = "ziptie", name = "Kabelbinder", price = 250, grams = 10, stack = true, tie = true, kind = "Zum Fesseln",
     use = "An Person mit erhobenen Händen"},
    {id = "rope", name = "Seil", price = 1200, grams = 900, w = 2, tie = true, kind = "Zum Fesseln",
     use = "An Person mit erhobenen Händen"},
}) do
    Goods[#Goods+1] = article
end

local function complete(index, good)
    good.index, good.w, good.h = index, good.w or 1, good.h or 1
    good.meal = (good.food or good.drink or good.kind == "Alkohol") and true
    return good
end

for index, good in ipairs(Goods) do Goods[good.id] = complete(index, good) end

-- Every number of the project leadership stands for an article, even before anybody knows more about it. So no piece can
-- make a profile unreadable, and it goes back into the profile unchanged. creations/register.lua fills in the rest.
local function created(goods, key)
    local index = Numbers.index(key)
    if not index then return end
    local id = Numbers.id(index)
    local good = {id = id, name = "Unbekannter Gegenstand", grams = 0, price = 0, created = true}
    for field, value in pairs(Extras[id] or {}) do good[field] = value end
    goods[index], goods[id] = complete(index, good), good
    return good
end

return setmetatable(Goods, {__index = created})
