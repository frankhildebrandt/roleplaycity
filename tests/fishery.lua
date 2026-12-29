local Game = require("games.linden")
local Atlas = require("games.linden.island.atlas")
local Stations = require("games.linden.island.stations")
local Scenery = require("games.linden.scenery")
local targets = require("games.linden.places.fishery")
local seating = require("tests.fishery_seating")
local paths = require("tests.fishery_paths")
local world = require("engine.world").new(Game.layout)
Game.prepare(world)

-- Run in isolation as well as with the combined island destination list.
local function arrivals(target)
    local saved = Atlas.targets[target.id]
    assert(not saved or saved == target, "Conflicting target " .. target.id)
    Atlas.targets[target.id] = target
    local party = {}
    for id = 1, Game.capacity do
        local p = Game.spawn(id, "Kalle")
        assert(Game.action(world, p, party, "travel:" .. target.id), target.name)
        local limit = id <= 16 and 2 or 11
        assert(math.abs(p.x-target.x) < limit and math.abs(p.z-target.z) < limit)
        assert(p.yaw == -target.yaw and world:height(p.x, p.z) > world.terrain.sea+.18)
        assert(not world:blocked(p.x, p.z, Game.radius))
        for _, other in ipairs(party) do
            assert((p.x-other.x)^2 + (p.z-other.z)^2 > (Game.radius*2)^2)
        end
        if id <= 16 then
            assert(Game.location(world, p) == target.name)
            local walker = {x = p.x, z = p.z}
            local sx, sz = -math.sin(p.yaw), -math.cos(p.yaw)
            local distance = 9.5-(p.x-target.x)*sx-(p.z-target.z)*sz
            local dx, dz = sx*distance, sz*distance
            world:move(walker, dx, dz, Game.radius)
            assert(math.abs(walker.x-p.x-dx)+math.abs(walker.z-p.z-dz) < .001,
                ("%s arrival %d cannot enter"):format(target.name, id))
        end
        party[id] = p
    end
    Atlas.targets[target.id] = saved
end

local function assets()
    local models, costs = 0, {0, 0, 0}
    for id, shape in pairs(world.objects.library) do
        if id:match("^fishery_") then
            models = models + 1
            local levels = shape.levels
            assert(#levels == 3 and levels[1].triangles > levels[2].triangles
                and levels[2].triangles > levels[3].triangles and levels[3].triangles > 0, id)
            for i, level in ipairs(levels) do
                assert(level.batches <= 5, id)
                costs[i] = costs[i]+level.triangles
            end
        end
    end
    print(("Westhafen %d models, %d/%d/%d triangles"):format(models, unpack(costs)))
    assert(models == 30 and costs[1] < 35000 and costs[2] < 18000 and costs[3] < 6000)
end

local function grounds(target)
    local site
    for _, candidate in ipairs(world.objects.places) do
        if candidate.target == target then site = candidate end
    end
    assert(site and site.lights, target.name)
    for _, list in ipairs({Atlas.stops, Atlas.plots, Atlas.venues, Atlas.ports, Atlas.reservations, Stations.list}) do
        for _, other in ipairs(list) do
            if other.id ~= target.id then
                assert(math.abs(site.x-other.x) > site.rx+(other.w or 24)/2
                    or math.abs(site.z-other.z) > site.rz+(other.d or 24)/2, other.name)
            end
        end
    end
    local lamps, tiles = {}, {}
    site.lights({light = function(_, x, y, z, radius, colour, power)
        assert(math.abs(x-site.x) < site.rx and math.abs(z-site.z) < site.rz and y > world:height(x, z))
        assert(colour and radius > 0 and power > 0)
        lamps[#lamps+1] = {x = x, y = y, z = z, count = 0}
    end})
    assert(#lamps > 0)
    world.grid:visit(site.x-48, site.z-48, site.x+48, site.z+48, function(cell)
        tiles[#tiles+1] = {cell = cell}
    end)
    Scenery.lights({light = function(_, x, y, z)
        for _, lamp in ipairs(lamps) do
            if lamp.x == x and lamp.y == y and lamp.z == z then lamp.count = lamp.count+1 end
        end
    end}, tiles, {lamps = 0})
    for _, lamp in ipairs(lamps) do assert(lamp.count == 1, target.name .. " lamp missing or drawn twice") end
end

assets()
local ids, seats = {}, 0
assert(#targets == 5)
for _, target in ipairs(targets) do
    assert(target.id:match("^[a-z0-9]+$") and not ids[target.id] and target.name and target.description)
    assert(target.x < -2450 and target.z > -1500 and target.z < 1000 and math.abs(target.yaw) <= math.pi)
    ids[target.id] = true
    local c, s = math.cos(target.yaw), -math.sin(target.yaw)
    local function point(x, z)
        return target.x+x*c+(z-8)*s, target.z-x*s+(z-8)*c
    end
    grounds(target)
    arrivals(target)
    paths(world, target, point)
    seats = seats+seating(world, target, point)
end
print(("Westhafen %d arrivals, %d accessible seats"):format(#targets*Game.capacity, seats))
