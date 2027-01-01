local Holdings = require("tests.holdings")
local Kit = require("tests.luggage")
local Fixture = require("tests.economy.fixture")
local Game = require("games.linden")
local Record = require("games.linden.economy.record")
local f = Fixture.new()
local p = f:join(1, "Nora")
local stranger, unseen = f:join(2, "Emil")
local function ask(message, result, revision)
    return f:action(p, message, result, revision)
end
local function refuse(message, status)
    local before, stored = assert(Record.encode(p.economy)), f.store:read(p.name)
    ask(message, status or "invalid")
    assert(Record.encode(p.economy) == before and f.store:read(p.name) == stored)
end
local function slot(bag, n)
    return bag.slots[n] and bag.slots[n].id
end

-- This literal predates slots. Every article stays in the column and row where its owner knew it.
local old = "583:345:11200:600:430:-:0:0:0:808:15:10200000000:03000000000:40000000010"
local loaded = assert(Record.decode(old))
local pack = Kit.worn(loaded, "back")
assert(Record.encode(assert(Record.decode(Record.encode(loaded)))) == Record.encode(loaded) and not next(loaded.quick))
assert(Kit.count(loaded.pocket, "bread") == 2 and Kit.count(pack, "apple") == 3 and Kit.count(loaded.locker, "water") == 4)
assert(slot(loaded.pocket, 1) == "water" and slot(loaded.pocket, 2) == "bread" and slot(loaded.pocket, 10) == "bread")
assert(slot(loaded.locker, 5) == "spark")
p.economy = loaded
local key = pack.key
local e = ask("drop pocket 2 pocket 3", "moved")
assert(slot(e.pocket, 3) == "bread" and not e.pocket.slots[2])
ask("drop pocket 2 pocket 3", "changed", 583)
refuse("drop pocket 1 pocket 2", "full")
refuse("drop pocket 1 pocket 25", "full")
refuse("drop pocket 3 pocket 8", "full")

-- Two articles change places if both fit there.
e = ask("drop pocket 1 " .. key .. " 1", "moved")
assert(slot(e.pocket, 1) == "apple" and slot(Kit.worn(e, "back"), 1) == "water")
e = ask("drop " .. key .. " 1 pocket 1", "moved")
assert(slot(e.pocket, 1) == "water" and slot(Kit.worn(e, "back"), 1) == "apple")
e = ask("drop pocket 3 " .. key .. " 0", "moved")
assert(slot(Kit.worn(e, "back"), 4) == "bread")
refuse("drop pocket 1 locker 8", "far")
refuse("drop pocket 3 " .. key .. " 1", "missing")
refuse("drop pocket 1 nowhere 1", "missing")
refuse("bind 3 spark", "missing")
for _, message in ipairs({"drop pocket 0 " .. key .. " 1", "drop pocket 1 " .. key .. " 97", "drop pocket 1 pocket 5 4",
    "drop pocket 01 pocket 1", "drop pocket 1 pocket 1", "drop pocket 1 pocket 0",
    "bind 0 water", "bind 9 apple", "quick 0", "quick 9", "quick 01", "quick 1 risk", "swap 3 3"}) do
    refuse(message)
end

-- The quick bar finds articles wherever they are stowed.
refuse("quick 8", "empty")
refuse("bind 8 pack")
ask("bind 8 water", "bound")
ask("bind 2 apple", "bound")
ask("swap 2 8", "bound")
e = ask("bind 1 apple", "bound")
assert(e.quick[1] == "apple" and e.quick[2] == "water" and not e.quick[8])
ask("bind 1 -", "bound")
refuse("bind 1 -", "missing")
f.store.failed = true
refuse("bind 7 bread", "error")
refuse("drop pocket 1 pocket 4", "error")
refuse("quick 2", "error")
f.store.failed = false
assert(not unseen.economy and not unseen.keyRevision)

f:visit(p, "motel")
e = ask("drop pocket 1 locker 0", "moved")
assert(Kit.count(e.locker, "water") == 5 and Kit.count(e.pocket, "water") == 0)
refuse("quick 2", "missing")
e = ask("drop locker 1 " .. key .. " 6", "moved")
assert(slot(Kit.worn(e, "back"), 6) == "water")
local saved = assert(Record.encode(e))
f.sim:leave(p.id)
p = f:join(3, "Nora")
assert(Record.encode(p.economy) == saved)
local revision = p.economy.revision
e = ask("quick 2", "used")
assert(Kit.count(Kit.worn(e, "back"), "water") == 0 and e.thirst == 0)
ask("quick 2", "changed", revision)
refuse("quick 2", "missing")
f:visit(p, "motel")
ask("drop locker 2 " .. key .. " 0", "moved")
refuse("quick 2", "satisfied")
for _, field in ipairs({"wave", "device", "car", "activity", "ragdoll", "bed", "lift", "carry", "climb"}) do
    p.state[field] = 1
    refuse("quick 2", "busy")
    p.state[field] = nil
end
p.state.wave = 0

-- Bound slots follow an article across bags, consumption and later purchases.
p.economy.hunger = 4000
ask("bind 7 bread", "bound")
ask("quick 7", "used")
e = ask("quick 7", "used")
assert(Kit.count(e.pocket, "bread") + Kit.count(Kit.worn(e, "back"), "bread") == 0 and e.quick[7] == "bread")
refuse("quick 7", "missing")
f:visit(p, "shop")
ask("buy bread bank", "bought")
ask("quick 7", "used")
f:visit(p, "kneipe")
ask("buy beer bank", "bought")
ask("buy beer bank", "bought")
ask("bind 3 beer", "bound")
ask("quick 3", "used")
refuse("quick 3", "active")
assert(p.economy.risk == 0 and Kit.count(p.economy.pocket, "beer") == 1)
p.resetGranted = true
assert(Game.characters.request(f.sim, p, "reset 32 " .. Holdings.basic(p.state.look) .. " Lea Hafen") == "reset")
assert(not next(f.sim.players[p.id].economy.quick))
