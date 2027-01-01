local Profiles = require("engine.profiles")
local Game = require("games.linden")
local Simulation = require("engine.simulation")
local Look = require("games.linden.character.look")
local Holdings = require("tests.holdings")
local Kit = require("tests.luggage")
local Bags = require("games.linden.economy.bags")
local Luggage = require("games.linden.economy.luggage")
local Ink = require("games.linden.tattoos.codec")
local Record = require("games.linden.economy.record")
local Money = require("games.linden.economy.money")
local Needs = require("games.linden.economy.needs")

local player = Game.spawn(1, "Alt")
local sim = Simulation.new(Game)
local function restore(data)
    local p = Game.spawn(2, "Alt")
    if Game.profile.restore(sim.world, p, {}, data, Game.radius) then return p end
end

-- Fixtures are assembled from the released fields, independent of the current writer.
local code = player.state.look
local closet = Holdings.initial(code)
local appearance = code .. " 8101010181110101 2 0\n0 4 0\n-\n38 Anna Küste\n"
local tattoo = assert(Ink.encode({Ink.default()}))
for i, header in ipairs({"linden1 ", "linden2 1 ", "linden3 3 0 1 ", "linden4 " .. tattoo .. " 3 0 1 "}) do
    local p = assert(restore(header .. appearance))
    assert(p.characterName == "Anna Küste" and p.characterAge == 38 and p.state.look == code)
    assert(p.resetUsed == (i > 1) and p.state.walk == (i >= 3 and 3 or 1))
    assert(p.ink == (i == 4 and tattoo or nil) and Holdings.same(p.closet, closet))
    assert(p.economy.cash == Money.cash and p.economy.bank == Money.bank)
    p.economy.cash, p.economy.bank, p.economy.pocket = 0, 0, Bags.new("pocket")
    local data = assert(Game.profile.encode(p))
    assert(data:match("^linden7 "))
    local back = assert(restore(data))
    assert(back.economy.cash == 0 and back.economy.bank == 0 and not next(back.economy.pocket.slots))
end

-- Use all the long legacy fields and all containers, including the exit pose of a seated visitor.
local look = Look.neutral()
for _, key in ipairs(Look.fields) do look[key] = Look.limits[key] end
player.state.look = Look.encode(look)
player.closet = Holdings.initial(player.state.look)
local designs = {}
for i = 1, #Ink.regions do designs[i] = Ink.default() end
player.ink = Ink.encode(designs)
player.created, player.characterName, player.characterAge = true, ("Ö"):rep(32), 99
player.state.walk, player.x, player.z = 6, -2.1, -2.6
assert(Game.action(sim.world, player, {player}, "use") and player.state.sitting)
local e = player.economy
e.cash, e.bank, e.revision = Money.limit, Money.limit, 99999999999
e.effect, e.remaining, e.risk = "spark", 210, Needs.delay
e.online, e.ticks = 2147483647, 59
e.hunger, e.thirst = Needs.hunger, Needs.thirst
e.pocket = Kit.fill("pocket", {apple = 1, bread = 1, pastry = 1, haze = 8})
Kit.pack(e, {water = 2, apple = 3, beer = 1, pastry = 8, haze = 8, spark = 8})
e.locker = Kit.fill("locker", {apple = 8, bread = 8, beer = 5, spirit = 2, coffee = 4, tide = 8, haze = 8, spark = 8})
local full = assert(Game.profile.encode(player))
assert(#full <= Profiles.limit)
local back = assert(restore(full))
assert(back.state.sitting and back.state.look == player.state.look and Holdings.same(back.closet, player.closet))
assert(back.characterName == player.characterName and back.ink == player.ink and #back.ink == 336)
assert(Record.encode(back.economy) == Record.encode(e))
print(("Economy with full wardrobe, all tattoos and all containers: %d / %d bytes"):format(#full, Profiles.limit))

local sample = assert(Record.encode(e))
for _, invalid in ipairs({
    "", "0", sample .. ":0", sample:sub(1, -2), "0" .. sample, sample:gsub("spark", "water"),
    sample:gsub("spark", "unknown"), sample:gsub(":59:", ":60:"), sample:gsub(":210:", ":211:"),
    sample:gsub("2147483647", "2147483648"), sample:gsub(":210:10:", ":210:11:"),
    sample:gsub(":210:", ":0:"), sample:gsub("99999999:", "999999999:"),
    sample:gsub("99999999:", "-100:"), sample:gsub("99999999:", "1.5:"),
    sample:gsub(":B", ":C"), sample:gsub(":B", ":B."), sample:gsub(",", ""), sample:gsub("%)", "))"),
    sample:gsub("098", "099"), sample:gsub(":B....", ":B0000"), (sample:gsub("%.%+", ".")),
}) do
    assert(not Record.decode(invalid) and not restore("linden5 " .. invalid .. " - 1 0 0 " .. appearance), invalid)
end
for _, bad in ipairs({
    {[1] = {id = "apple", count = 0}}, {[1] = {id = "apple", count = 2}}, {[1] = {id = "haze", count = 9}},
    {[32] = {id = "bread", count = 1}}, {[33] = {id = "apple", count = 1}},
    {[1] = {id = "bread", count = 1}, [2] = {id = "apple", count = 1}}, {[1] = Bags.new("food")},
}) do
    e.pocket.slots = bad
    assert(not Game.profile.encode(player))
end

-- An append grows the separate journal without eating into the profile or its economy record.
local profiles = {store = {}, save = function() return true end}
local journal = require("games.linden.tattoos.journal")
local layer = require("games.linden.tattoos.layer").encode({
    body = look.body, motif = 64, dye = 9, face = 70, u = 300, v = 300, size = 100, angle = 20,
})
assert(Game.profile.attach(back, profiles.store))
for _ = 1, 1000 do assert(journal.commit(profiles, back, layer)) end
local complete = assert(Game.profile.encode(back))
assert(#complete == #full + 23 and #complete <= Profiles.limit)
local again = assert(restore(complete))
assert(Game.profile.attach(again, profiles.store))
assert(again.book.base == player.ink and again.book.count == 1000)
assert(Record.encode(again.economy) == sample)
assert(journal.commit(profiles, again, nil))
assert(Record.encode(again.economy) == sample and not again.ink)
print(("Full profile including 1,000 additional tattoos: %d / %d bytes"):format(#complete, Profiles.limit))

-- Fill every field of a figure and its locker with the bags that gain the most room, each down to the last field.
local smoke = {"smokeslate", "smokeruby", "smokemist", "smokecrown", "smokecut", "smokespindle"}
local turn = 0
local function add(bag, thing)
    return Bags.load(bag) + Bags.weight(thing) <= Luggage[bag.id].load and not Bags.stow(bag, thing)
end
local function stuff(id)
    local bag = Bags.new(id)
    for _, inner in ipairs({"briefcase", "shopping", "food"}) do
        while Bags.accepts(bag, inner) and add(bag, stuff(inner)) do end
    end
    local function small()
        turn = turn + 1
        return Bags.article(id == "food" and "pastry" or smoke[turn % #smoke + 1])
    end
    while add(bag, small()) do end
    return bag
end
local data = back.economy
data.revision, data.garage = 999999999999, {}
for kind in ipairs(require("games.linden.vehicles.catalog")) do data.garage[kind] = "100000" end
data.pocket, data.locker = stuff("pocket"), stuff("locker")
Kit.wear(data, "back", stuff("pack"))
Kit.wear(data, "left", stuff("suitcase"))
Kit.wear(data, "right", stuff("suitcase"))
data.quick = {"beer", "water", "apple", "haze", "pastry", "bread", "spark", "tide"}
local code = assert(Record.encode(data))
assert(#code < Record.limit / 2, #code)
local started = clock.now()
for _ = 1, 20 do assert(Record.decode(code)) end
print(("Every field of a person and a locker: %d / %d bytes, %.1f ms to read"):format(#code, Record.limit,
    (clock.now() - started) * 50))
local packed = assert(Game.profile.encode(back))
assert(#packed <= Profiles.limit and Record.encode(assert(restore(packed)).economy) == code)

-- Articles and bags keep their place, name and content.
local one = Record.new()
local pack, holster = Kit.pack(one, {apple = 2}), Kit.fill("holster", {pistol = 1})
assert(not Bags.stow(pack, holster))
Kit.wear(one, "right", Bags.article("coffee"))
local copy = Record.copy(one)
local inner = Kit.worn(copy, "back").slots[3]
assert(Kit.worn(copy, "back").key == pack.key and inner.key == holster.key and inner.slots[1].id == "pistol")
assert(Kit.worn(copy, "right").id == "coffee" and Record.encode(copy) == Record.encode(one))
copy.cash = copy.cash + 1
assert(one.cash ~= copy.cash)
copy.cash = -1
assert(not pcall(Record.copy, copy))

-- Bags saved before the larger grid: the counts of every release, with and without positions.
local head, tail = "7:345:11200:600:430:-:0:0:0:808:15:", ":G" .. code:match(":G([^:]+)")
local function legacy(pocket, back, locker, rest)
    return Record.decode(head .. pocket .. ":" .. (back or "-") .. ":" .. (locker or "-") .. (rest or ""))
end
local starter = "10100000000"
local positions = "C00A" .. ("0"):rep(32) .. "A000000C"
local placed = assert(legacy(starter, nil, nil, ":S" .. positions .. tail))
assert(placed.pocket.slots[1].id == "bread" and placed.pocket.slots[4].id == "water" and not Kit.worn(placed, "back"))
assert(placed.quick[1] == "water" and placed.quick[8] == "bread" and placed.garage)
for _, bad in ipairs({positions:sub(1, -2), positions .. "A", "A" .. positions:sub(2),
    "CA00" .. positions:sub(5), "A00C" .. positions:sub(5), "C000A000" .. positions:sub(9),
    "0" .. positions:sub(2), positions:sub(1, 4) .. "B" .. positions:sub(6), positions:sub(1, -2) .. "A",
    positions:sub(1, -2) .. "j", positions .. ":S" .. positions, ("0"):rep(44)}) do
    assert(not legacy(starter, nil, nil, ":S" .. bad), bad)
end
for _, bad in ipairs({"1010000000", "90000000000", "40000000000", "101000000000", "1x100000000", "-",
    "11111000000", "1" .. ("0"):rep(33) .. "1"}) do
    assert(not legacy(bad), bad)
end

-- An oversized bag from before the grid loses nothing, and the largest old pack still fits.
for _, case in ipairs({{"08020000000"}, {starter, "08888880000"}, {starter, "00080000" .. "888"},
    {starter, nil, "08080000000" .. ("0"):rep(4) .. "888888"}}) do
    local old = legacy(unpack(case, 1, 3))
    if case[2] ~= "08888880000" then
        assert(old and Record.encode(old))
        local wanted = {}
        for i = 1, 3 do
            for digit in (case[i] or ""):gmatch("%d") do wanted[#wanted+1] = tonumber(digit) end
        end
        local sum, found = 0, 0
        for _, count in ipairs(wanted) do sum = sum + count end
        for _, bag in pairs({old.pocket, Kit.worn(old, "back"), old.locker}) do
            for _, thing in pairs(bag.slots) do found = found + thing.count end
        end
        assert(sum == found)
    else
        assert(not old)
    end
end
for _, bad in ipairs({{[0] = "bread"}, {[9] = "apple"}, {"water", "water"}, {"pack"}, {"unknown"}}) do
    local record = Record.new()
    record.quick = bad
    assert(not Record.encode(record))
end
