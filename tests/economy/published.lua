-- A profile as the release before the defibrillator stored it, and the places of all articles in saved profiles.
local Carried = require("games.linden.economy.carried")
local Fixture = require("tests.economy.fixture")
local Game = require("games.linden")
local Goods = require("games.linden.economy.goods")
local Luggage = require("games.linden.economy.luggage")
local Kit = require("tests.luggage")
local Measures = require("games.linden.aid.measures")
local Record = require("games.linden.economy.record")

-- These places are final. Whatever comes later follows behind them.
local published = {
    "water", "apple", "bread", "pastry", "coffee", "stew", "beer", "spirit", "haze", "spark", "tide", "moewenrot",
    "sturmflut", "deichgruen", "leuchtfeuer", "smokeslate", "smokeruby", "smokemist", "smokecrown", "smokecut",
    "smokespindle", "knife", "bat", "crowbar", "pistol", "burger", "fries", "cola", "bandage", "salve", "pack", "suitcase",
    "briefcase", "sports", "shopping", "holster", "food", "defi", "tablets", "antibiotic", "painscript", "germscript",
    "seeruh", "windstille", "tiefblau", "seeruhscript", "windstillescript", "tiefblauscript", "parcel", "ziptie", "rope",
}
for index, id in ipairs(published) do
    assert(Goods[index].id == id and Goods[id].index == index, ("Article %d is %s instead of %s"):format(index, Goods[index].id, id))
end

-- Written by the code of f2644d78 and never to be changed: bandages and salves in every place, and each article once.
local saved = [[
linden7 0 1:50000:500000:0:0:-:0:0:0:0:0:B0102102095030T1040T1050U1.010V(ruck,010110201103041040O1050T1060T1070T1080T1090T10A0T10B0T10C0T10F0T10H0U10I0U10J0U10K0U10L0Z(tuete,010S1020T1030U1))020a(holster1,010P1)030T1040W(koffer,01031030T1040T1050T1060U1070U1080X(akte,010U1)).+010X(fach33,)060Y(fach34,)0C0Z(fach35,)0F0a(fach36,)0l0b(fach37,)110111202113031150411C0511D0611I0711J0811K0911L0A11M0B11N0C11P0D11R0E11T0F11V0G11W0H11X0I11a0J11b0K11c0L11d0M11f0N11g0O11h0P11j0Q11l0R11m0S11n0T11o0U1.0T0U0P0000000000 - 1 0 0 l2tcK7UhikscJJBWGBZX130S000pDy 2 0
-0.5 6.3499999999999996 -0.14999999999999999
-
29 Nora West
00L - Arbeitslatz
20P - Arbeitsshirt
B0604 - Arbeitshose
E03 - Shorts · Schwarz
I - Anthrazit
K01 - Weiß
M03 - Hut
W01 - Stecker
W03 - Anhänger
]]

local f = Fixture.new()
local p = f:join(1, "Nora")
assert(Game.profile.restore(f.sim.world, p, {}, saved, Game.radius), "The published profile is broken")
local e = p.economy
assert(Record.encode(e) == saved:match("^linden7 %d (%S+)"), "The profile changed on the way through")

-- Name the content the way its owner sees it.
local function content(key)
    local bag, list = assert(Carried.container(e, key), key), {}
    for id, count in pairs(Kit.tally(bag)) do list[#list+1] = count .. " " .. id end
    table.sort(list)
    return table.concat(list, ", ")
end
local expected = {
    pocket = "1 apple, 1 salve, 2 bandage, 5 haze",
    worn = "1 bandage, 1 holster, 1 pack, 1 suitcase",
    ruck = "1 crowbar, 1 pastry, 1 shopping, 2 water, 4 salve, 9 bandage",
    tuete = "1 bandage, 1 cola, 1 salve",
    koffer = "1 bread, 1 briefcase, 2 salve, 3 bandage",
    akte = "1 salve",
    holster1 = "1 pistol",
}
for key, list in pairs(expected) do assert(content(key) == list, key .. ": " .. content(key)) end
local locker = Kit.tally(e.locker)
for index = 1, 37 do
    local id = published[index]
    assert(locker[id] == (id ~= "pack" and id ~= "suitcase" and 1 or nil), id .. " in the locker")
end
assert(e.quick[1] == "bandage" and e.quick[2] == "salve" and e.quick[3] == "pistol")

-- Bandages and salves bought before first aid work like the new ones, one by one, and stack from now on.
assert(Carried.count(e, "bandage") == 16 and Carried.count(e, "salve") == 9)
p.wounds, p.injury = 50, {bleeding = 60}
f:action(p, "quick 1", "bandaging")
for _ = 1, 60 * Measures.bandage.seconds + 10 do f.sim:step() end
assert(p.injury.dressed and Carried.count(p.economy, "bandage") == 15)
-- Salve takes a free hand now, so put the plastic bag out of it for a moment.
local left = Luggage.places.left
local carried = p.economy.worn.slots[left]
f:action(p, "quick 2", "hands")
p.economy.worn.slots[left] = nil
f:action(p, "quick 2", "tended")
p.economy.worn.slots[left] = carried
assert(p.remedy and Carried.count(p.economy, "salve") == 8)
e = p.economy
local slots = {}
for slot, thing in pairs(Carried.container(e, "ruck").slots) do
    if thing.id == "bandage" then slots[#slots+1] = slot end
end
f:action(p, ("drop ruck %d ruck %d"):format(slots[1], slots[2]), "moved")
e = p.economy
local stack = Carried.container(e, "ruck").slots[slots[2]]
assert(stack.id == "bandage" and stack.count == 2 and Carried.count(e, "bandage") == 15)
