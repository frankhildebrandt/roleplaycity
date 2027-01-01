-- The server sets the beginning, the duration and the end of a meal. Only the end uses the article up.
local Bags = require("games.linden.economy.bags")
local Carried = require("games.linden.economy.carried")
local Consume = require("games.linden.consume")
local Fixture = require("tests.economy.fixture")
local Game = require("games.linden")
local Kit = require("tests.luggage")
local kinds = require("games.linden.consume.kinds")
local f = Fixture.new()
local p, inbox = f:join(1, "Nora")
local q = f:join(2, "Emil")
local home = {x = -108, z = 80}

local function place(player, x, z)
    player.x, player.z, player.speed = x, z, 0
    f.sim.interest:update(player)
    f.sim.world.occupants:update(player)
end

local function prepare(goods)
    p.economy = require("games.linden.economy.record").copy(p.economy)
    p.economy.pocket, p.economy.worn = Kit.fill("pocket", goods), Bags.new("worn")
    p.economy.thirst, p.economy.hunger, p.economy.effect, p.economy.remaining = 3000, 3000, nil, 0
    place(p, home.x, home.z)
end
local function count(id) return Carried.count(p.economy, id) end
local function use(id, expected) return f:action(p, "use " .. Kit.at(p.economy.pocket, id), expected) end
local function wait(seconds) for _ = 1, seconds * 20 do Consume.step(f.sim.service, p, 1 / 20) end end
local function told() return f.sent[#f.sent][2] end

-- It takes its time, whatever else the client asks for meanwhile.
prepare({water = 3, apple = 1})
place(q, home.x, home.z - 1)
use("water", "started")
assert(p.state.consume == "water" and p.state.consumeAge == 0 and p.economy.thirst == 3000)
wait(3.05)
assert(p.state.consumeAge == 3 and count("water") == 3)
use("apple", "eating")
wait(kinds("water").seconds - 3.2)
assert(p.meal and count("water") == 3 and p.economy.thirst == 3000)
wait(0.2)
assert(not p.meal and not p.state.consume and not p.state.consumeAge)
assert(count("water") == 2 and p.economy.thirst < 3000 and count("apple") == 1 and inbox.economy.status == "used")

-- The same key breaks off, and so does the key for cancelling. Nothing is lost and nothing works.
local thirst = p.economy.thirst
use("water", "started")
wait(11)
use("water", "stopped")
assert(not p.state.consume and count("water") == 2 and p.economy.thirst == thirst)
use("water", "started")
assert(Game.action(f.sim.world, p, f.sim.players, "cancel") and not p.meal and told() == "econ meal stopped")
wait(20)
assert(count("water") == 2 and p.economy.thirst == thirst and inbox.aidNote.text:find("Abgebrochen"))

-- Everything that needs the hands or the whole body ends it, walking does not.
local ends = {
    running = function() p.speed = 5.8 end, jumping = function() p.state.lift = 0.3 end,
    fainting = function() p.state.ragdoll = true end, weapon = function() p.state.weapon = 1 end,
    cuffs = function() p.state.cuffs = 1 end, swimming = function() p.state.depth = 0 end,
    driving = function() p.state.car, p.state.seat = 3, 1 end, tablet = function() p.state.device = 2 end,
    phone = function() p.state.device = 1 end, carrying = function() p.state.carry = 3 end,
    sleeping = function() p.economy.rest = 100 end, helping = function() p.care = {} end,
}
local function calm()
    p.care, p.speed, p.economy.rest = nil, 0, 0
    for _, key in ipairs({"lift", "ragdoll", "weapon", "cuffs", "depth", "car", "seat", "device", "carry", "sitting"}) do p.state[key] = nil end
end
for name, begin in pairs(ends) do
    use("water", "started")
    wait(1)
    begin()
    wait(0.1)
    assert(not p.meal and not p.state.consume and count("water") == 2, name)
    calm()
end
local goes = {
    walking = function() p.speed = 3.25 end, sitting = function() p.state.sitting = true end,
    riding = function() p.state.car, p.state.seat = 3, 2 end,
}
for name, begin in pairs(goes) do
    prepare({water = 1})
    begin()
    use("water", "started")
    wait(kinds("water").seconds + 0.1)
    assert(count("water") == 0, name)
    calm()
end

-- A phone is always in the right hand, so the left one drinks. A tray takes both hands.
prepare({water = 2, stew = 1})
p.state.device = 1
use("water", "started")
assert(p.state.consumeLeft)
wait(3)
assert(p.meal)
Consume.stop(f.sim.service, p)
use("stew", "hands")
p.state.device = nil
Kit.wear(p.economy, "right", Bags.article("apple", 1))
use("stew", "hands")
use("water", "started")
assert(p.state.consumeLeft)
Consume.stop(f.sim.service, p)
Kit.wear(p.economy, "left", Bags.article("bread", 1))
use("water", "hands")
f:action(p, "use " .. Kit.at(p.economy.worn, "bread"), "started")
assert(p.state.consumeLeft)

Consume.stop(f.sim.service, p)

-- Whoever gives the article away on the way to the mouth has nothing left to eat. Another piece of it will do.
prepare({water = 1})
f:visit(p, "motel")
p.economy.locker = Bags.new("locker")
use("water", "started")
wait(2)
f:action(p, "drop " .. Kit.at(p.economy.pocket, "water") .. " locker 0", "moved")
wait(0.1)
assert(not p.meal and told() == "econ meal missing" and p.economy.thirst == 3000)
prepare({water = 2})
use("water", "started")
f:action(p, "drop " .. Kit.at(p.economy.pocket, "water") .. " pocket 9", "moved")
wait(kinds("water").seconds + 0.1)
assert(count("water") == 1 and p.economy.thirst < 3000)

-- A meal ends with the connection.
use("water", "started")
f.sim:leave(p.id)
p, inbox = f:join(1, "Nora")
assert(not p.meal and not p.state.consume and count("water") == 1)
