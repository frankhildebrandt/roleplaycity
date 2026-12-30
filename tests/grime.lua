-- The server collects dirt with the way and hands it to every client. Rain rinses only a part of it off, and roofs keep
-- vehicles dry.
local Dirt = require("games.linden.vehicles.dirt")
local Moisture = require("games.linden.vehicles.moisture")
local Fleet = require("games.linden.vehicles")
local Garage = require("games.linden.replication.garage")
local Condition = require("games.linden.replication.condition")
local Terrain = require("games.linden.island.terrain")
local roof = {x = 0, z = 0, w = 9, d = 9, y = 3, h = 0.2}
local cell = {shops = {}, solids = {}}
local climate = {seconds = 0, weather = {0, 0, 0, 0}}
local world = {grid = {at = function() return cell end}, open = {}, environment = climate,
               height = function(_, x, z) return Terrain.height(x, z) end}

local function car(x, z)
    return {x = x, z = z, y = Terrain.height(x, z), dirt = 0}
end

-- Drive on the spot, so the ground stays the same.
local function drive(x, z, wet)
    climate.weather[4] = wet
    local driven = car(x, z)
    for _ = 1, 1000 do Dirt.drive(world, driven, 0.7) end
    return driven.dirt
end

local road, wetRoad = drive(-108, 50, 0), drive(-108, 50, 1)
local gravel, earth = drive(-2704, -2196, 0), drive(-3000, -4000, 0)
print(("700 m of dry road %.3f, wet road %.3f, gravel %.3f, earth %.3f"):format(road, wetRoad, gravel, earth))
assert(road > 0 and wetRoad > 3 * road and gravel > 3 * road and earth > 3 * road)

-- Heavy rain leaves the stubborn part, drizzle and a roof leave everything.
local function rinse(rain, covered)
    climate.weather[2], cell.solids[1] = rain, covered and roof or nil
    roof.y = Terrain.height(0, 0) + 3
    local parked = car(0, 0)
    parked.dirt = 0.9
    world.vehicles = {list = {parked}}
    for _ = 1, 700 do Dirt.rinse(world, 1) end
    return parked.dirt
end
assert(rinse(1, false) == Dirt.stubborn and rinse(1, true) == 0.9 and rinse(0.3, false) == 0.9)

-- In the open a vehicle is as wet as the road, whoever looks and since when. Below a roof it dries, and stays dry.
cell.solids[1], climate.weather = nil, {1, 1, 0, 1}
local watched, late = car(0, 0), car(0, 0)
for second = 0, 30 do
    climate.seconds = second
    Moisture.advance(world, watched)
end
assert(watched.moisture.amount == 1 and Moisture.advance(world, late) == 1)
watched.shelter, cell.solids[1] = nil, roof
climate.seconds = 31
local entrance = Moisture.advance(world, watched)
assert(entrance > 0.9 and entrance < 1 and Moisture.advance(world, car(0, 0)) == 0)
for second = 32, 32 + Moisture.drying do
    climate.seconds = second
    Moisture.advance(world, watched)
end
assert(watched.moisture.amount == 0)
cell.solids[1], climate.weather = nil, {0.76, 0, 0.13, 0.08}
assert(Moisture.advance(world, car(0, 0)) == 0, "Clouds alone wet a vehicle")

-- Two clients receive the same dirt over the reliable lane, also the one who joins later.
local source, sender = Fleet.new(world), nil
sender = {fleet = source, garage = {}}
Garage.diff(sender, 1)
local receivers = {}
for i = 1, 2 do
    receivers[i] = {cars = Fleet.new(world).list, fittings = {}, roofs = {}}
end
source.list[1].dirt, source.list[1].energy, source.list[2].dirt = 0.7, 0.25, 1
local changes = Garage.diff(sender, 3)
for _, data in ipairs(changes) do assert(Garage.receive(receivers[1], data)) end
local _, joining = Garage.diff(sender, 6, true)
for _, data in ipairs(joining) do assert(#data <= 1024 and Garage.receive(receivers[2], data)) end
for id = 1, 2 do
    local first, second = receivers[1].cars[id], receivers[2].cars[id]
    assert(first.dirt == second.dirt and math.abs(first.dirt - source.list[id].dirt) < 0.01)
    assert(first.energy == second.energy and first.energy == source.list[id].energy)
end
source.list[1].dirt = source.list[1].dirt + 0.001
assert(not Garage.diff(sender, 9), "Tiny changes travel over the network")
source.list[1].dirt, source.list[1].energy, source.list[2].dirt = 0, 1, 0
for _, data in ipairs(Garage.diff(sender, 12)) do assert(Garage.receive(receivers[1], data)) end
assert(receivers[1].cars[1].dirt == 0 and Condition.sample(receivers[1].cars[1]) == Condition.new)
