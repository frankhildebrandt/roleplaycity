local Holdings = require("tests.holdings")
local Bags = require("games.linden.economy.bags")
local Fixture = require("tests.economy.fixture")
local Game = require("games.linden")
local Protocol = require("engine.protocol")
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

-- This literal predates slots. Restoring it cannot redistribute or replace any goods.
local old = "583:345:11200:600:430:-:0:0:0:808:15:10200000000:03000000000:40000000010"
local loaded = assert(Record.decode(old))
assert(Record.encode(loaded) == old and not next(loaded.quick))
assert(loaded.pocket.bread == 2 and loaded.pack.apple == 3 and loaded.locker.water == 4)
assert(Bags.row(loaded, "locker")[5] == "spark")
p.economy = loaded
local before = Protocol.snapshot(f.sim, stranger)
f.sent = {}
local e = ask("drop pocket 2 pocket 3", "moved")
assert(Bags.row(e, "pocket")[3] == "bread" and not Bags.row(e, "pocket")[2])
ask("drop pocket 2 pocket 3", "changed", loaded.revision)
refuse("drop pocket 1 pocket 3", "full")
ask("drop pocket 6 pack 4", "moved")
e = ask("drop pocket 1 pocket 3", "moved")
assert(Bags.row(e, "pocket")[3] == "water" and Bags.row(e, "pocket")[1] == "bread")
refuse("drop pocket 1 pack 1", "full")
ask("drop pack 2 pack 8", "moved")
e = ask("drop pocket 1 pack 1", "moved")
assert(e.pack.bread == 2 and e.pocket.apple == 1 and e.pack.apple == 2 and not e.pocket.bread)
assert(Bags.row(e, "pocket")[3] == "water")
e = ask("move pack pocket bread 4", "moved")
assert(Bags.row(e, "pocket")[5] == "bread" and e.pack.bread == 1)
ask("drop pocket 3 pocket 4", "moved")
e = ask("drop pack 1 pocket 2", "moved")
assert(not e.pack.bread and e.pocket.bread == 2)
refuse("drop pocket 4 locker 8", "far")
refuse("drop pocket 3 pack 1", "missing")
refuse("bind 3 spark", "missing")
for _, message in ipairs({"drop pack 1 pack 1", "drop pocket 0 pack 1", "drop pocket 9 pack 1",
    "drop pocket 1 pack 13", "drop pocket 1 wallet 1", "drop pocket 1 pack 1 4", "drop pocket 01 pack 1",
    "bind 0 water", "bind 9 apple", "quick 0", "quick 9", "quick 01", "quick 1 risk", "swap 3 3"}) do
    refuse(message)
end
refuse("quick 8", "empty")
ask("bind 8 water", "bound")
ask("bind 2 apple", "bound")
ask("swap 2 8", "bound")
e = ask("bind 1 apple", "bound")
assert(e.quick[1] == "apple" and e.quick[2] == "water" and not e.quick[8])
ask("bind 1 -", "bound")
refuse("bind 1 -", "missing")
f.store.failed = true
refuse("bind 7 bread", "error")
refuse("drop pocket 2 pack 4", "error")
refuse("quick 2", "error")
f.store.failed = false
for _, message in ipairs(f.sent) do assert(message[1] == p.id) end
assert(not unseen.economy and not unseen.keyRevision)
assert(Protocol.snapshot(f.sim, stranger):gsub("^S %d+", "S") == before:gsub("^S %d+", "S"))

f:visit(p, "motel")
refuse("drop locker 1 pocket 7", "full")
e = ask("drop pocket 4 locker 8", "moved")
assert(e.locker.water == 5 and not e.pocket.water)
refuse("quick 2", "missing")
e = ask("drop locker 8 pack 6", "moved")
assert(e.pack.water == 1 and Bags.row(e, "pack")[6] == "water")
local saved = assert(Record.encode(e))
f.sim:leave(p.id)
p = f:join(3, "Nora")
assert(Record.encode(p.economy) == saved)
local revision = p.economy.revision
e = ask("quick 2", "used")
assert(not e.pack.water and e.thirst == 0)
ask("quick 2", "changed", revision)
refuse("quick 2", "missing")
f:visit(p, "motel")
ask("move locker pack water", "moved")
refuse("quick 2", "satisfied")
for _, key in ipairs({"wave", "device", "car", "activity", "ragdoll", "bed", "lift", "carry", "climb"}) do
    p.state[key] = 1
    refuse("quick 2", "busy")
    p.state[key] = nil
end
p.state.wave = 0

-- Bound slots follow an article across bags, consumption and later purchases.
p.economy.hunger = 4000
ask("bind 7 bread", "bound")
ask("quick 7", "used")
e = ask("quick 7", "used")
assert(not e.pocket.bread and e.quick[7] == "bread")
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
assert(p.economy.risk == 0 and p.economy.pocket.beer == 1)
p.resetGranted = true
assert(Game.characters.request(f.sim, p, "reset 32 " .. Holdings.basic(p.state.look) .. " Lea Hafen") == "reset")
assert(not next(f.sim.players[p.id].economy.quick))
