-- The landing at Mist Wharf: closed paving, free ways to the gate and the bus, a clear view inland and usable benches.
local Game = require("games.linden")
local Site = require("games.linden.klint.wharf.site")
local Grounds = require("games.linden.klint.grounds")
local Routes = require("games.linden.klint.transit.routes")
local Terrain = require("games.linden.island.terrain")
local usable = require("tests.usable")
local world = require("engine.world").new(Game.layout)
local step = 0.25

-- Nothing sinks to the bare ground and no edge is higher than a kerb.
for z = Site.quay - 0.5, Site.back, step do
    for x = Site.west(z) + 0.3, Site.east(z) - 0.3, step do
        local h = Terrain.height(x, z)
        assert(h > 0.04 and h < 0.2, ("hole at %.2f / %.2f"):format(x, z))
        assert(math.abs(h - Terrain.height(x, z + step)) < 0.16)
        assert(select(2, Grounds.sample(x, z)) ~= "grass", "grass below the paving")
    end
end

-- A group with luggage fits through side by side.
local function open(x, z, u, v, radius)
    local length = math.sqrt((u - x) ^ 2 + (v - z) ^ 2)
    for i = 0, math.ceil(length / 0.2) do
        local t = i / math.ceil(length / 0.2)
        local px, pz = x + (u - x) * t, z + (v - z) * t
        assert(not world:blocked(px, pz, radius), ("blocked at %.1f / %.1f"):format(px, pz))
    end
end

local stop = Routes.stops.pier.arrival
open(Site.x, Site.road, Site.x, 11523.5, 1.4)
open(Site.x, Site.road, Site.x, Site.back, 3.4)
open(Site.x, Site.road, 403.8, 11533, 0.9)
open(403.8, 11533, 403.8, 11543, 0.9)
open(403.8, 11543, 400.5, 11546, 0.9)
open(400.5, 11546, stop.x, stop.z, 0.9)

-- The benches rest on the paving.
for _, item in ipairs(world.objects.all) do
    if item.x > 387 and item.x < 429 and item.z > Site.rail and item.z < 11547 then
        assert(math.abs(item.y - Terrain.height(item.x, item.z)) < 0.01, item.shape.file)
    end
end

local seats = usable(world, {x1 = 386.9, x2 = 429, z1 = Site.rail + 0.1, z2 = 11547.5, start = {x = Site.x, z = Site.road}})
assert(seats >= 14, seats)
print(("Mist Wharf · paved from wall to wall, %d seats"):format(seats))
