local Bags = require("games.linden.economy.bags")
local Fixture = require("tests.economy.fixture")
local Profiles = require("engine.profiles")
-- Everybody finds the bags that lie around, whatever their place on the server, in steps of the real simulation.
local directory = os.tmpname()
os.remove(directory)
assert(os.ensureDirectory(directory))
local places, near, far = 12, {x = 0, z = 5}, {x = 300, z = 5}

local function put(f, player, spot)
    player.x, player.z, player.state.floor = spot.x + player.id % 4, spot.z + math.floor(player.id / 4), 0
    f.sim.interest:update(player)
end
local function enter(f, id, spot)
    put(f, f:join(id, "N" .. string.char(96 + id)), spot)
end
-- One second is enough for everybody's turn.
local function meet(f, key, occasion)
    for _ = 1, 60 do f.sim:step() end
    for id = 1, places do assert(f.inbox[id].ground[key], ("Place %d misses the bag after %s"):format(id, occasion)) end
end

local f = Fixture.new(Profiles.new(directory))
for id = 1, places do enter(f, id, far) end
local player, bag = f.sim.players[1], Bags.new("pack")
assert(not f.sim.service.ground:book(player, player.economy, bag.key, {x = 2, z = 5, yaw = 0, floor = 0}, bag))
for _ = 1, 60 do f.sim:step() end
for id = 1, places do assert(not f.inbox[id].ground[bag.key]) end

for id = 1, places do put(f, f.sim.players[id], near) end
meet(f, bag.key, "a walk from afar")
for id = 1, places do f.sim:leave(id) end
for id = 1, places do enter(f, id, near) end
meet(f, bag.key, "a new login")
for id = 1, places do f.sim:leave(id) end
assert(f.sim:flush())
f = Fixture.new(Profiles.new(directory))
for id = 1, places do enter(f, id, near) end
meet(f, bag.key, "a restart of the server")

for id = 1, places do assert(os.remove(f.store:path(f.sim.players[id].name))) end
assert(os.remove(f.store:path("@0:0")))
os.remove(directory)
