local Profiles = require("engine.profiles")
local Game = require("games.linden")
local Simulation = require("engine.simulation")
local Look = require("games.linden.character.look")
local Holdings = require("tests.holdings")
local Ink = require("games.linden.tattoos.codec")
local Record = require("games.linden.economy.record")
local Goods = require("games.linden.economy.goods")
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
    p.economy.cash, p.economy.bank, p.economy.pocket = 0, 0, {}
    local data = assert(Game.profile.encode(p))
    assert(data:match("^linden7 "))
    local back = assert(restore(data))
    assert(back.economy.cash == 0 and back.economy.bank == 0 and not next(back.economy.pocket))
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
e.pocket = {apple = 1, bread = 1, pastry = 1, haze = 8}
e.pack = {water = 2, apple = 3, beer = 1, pastry = 8, haze = 8, spark = 8}
e.locker = {apple = 8, bread = 8, beer = 5, spirit = 2, coffee = 4, tide = 8, haze = 8, spark = 8}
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
    (sample:gsub(":%d+$", ":99999999999")),
}) do
    assert(not Record.decode(invalid) and not restore("linden5 " .. invalid .. " - 1 0 0 " .. appearance))
end
for _, bad in ipairs({{water = 4}, {water = 0}, {haze = 9}, {apple = -1}, {water = 1.1},
                    {fake = 1}, {water = 1, apple = 1, pastry = 1, bread = 1, coffee = 1}}) do
    e.pocket = bad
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

-- Save the same character with all positions, eight shortcuts and one fit per vehicle.
local Bags = require("games.linden.economy.bags")
local data = back.economy
data.revision, data.garage = 999999999999, {}
for kind in ipairs(require("games.linden.vehicles.catalog")) do data.garage[kind] = "100000" end
local garage = assert(Record.encode(data)):match("(:G.+)$")
for _, kind in ipairs({"pocket", "pack", "locker"}) do
    data[kind] = {water = 1, bread = 1, apple = 3, haze = 8}
    local row = Bags.row(data, kind)
    for i, id in pairs(row) do
        if id == "haze" then row[4], row[i] = id, row[4] break end
    end
    Bags.arrange(data, kind, row)
end
data.quick = {"beer", "water", "apple", "haze", "pastry", "bread", "spark", "tide"}
local packed = assert(Game.profile.encode(back))
local code = assert(Record.encode(data))
assert(#packed <= Profiles.limit and code:sub(-#garage) == garage)
assert(Record.encode(assert(restore(packed)).economy) == code)
assert(not restore((packed:gsub(":S.", ":SZ"))))
print(("With ordered stacks, eight bindings and garage: %d / %d bytes"):format(#packed, Profiles.limit))

local plain = assert(Record.encode(Record.new()))
local positions = "C00A" .. ("0"):rep(32) .. "A000000C"
assert(Record.decode(plain .. ":S" .. positions))
for _, bad in ipairs({positions:sub(1, -2), positions .. "A", "A" .. positions:sub(2),
    "CA00" .. positions:sub(5), "A00C" .. positions:sub(5), "C000A000" .. positions:sub(9),
    "0" .. positions:sub(2), positions:sub(1, 4) .. "B" .. positions:sub(6), positions:sub(1, -2) .. "A",
    positions:sub(1, -2) .. string.char((#Goods < 26 and 65 or 71) + #Goods), positions .. ":S" .. positions, ("0"):rep(44)}) do
    assert(not Record.decode(plain .. ":S" .. bad), bad)
end
for _, bad in ipairs({{[0] = "bread"}, {[9] = "apple"}, {"water", "water"}, {"pack"}, {false}, {3}}) do
    local record = Record.new()
    record.quick = bad
    assert(not Record.encode(record))
end
