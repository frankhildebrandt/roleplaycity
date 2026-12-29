local Game = require("games.linden")
local Atlas = require("games.linden.island.atlas")
local arrival = require("games.linden.island.arrival")
local Lanes = require("games.linden.island.lanes")
local Stations = require("games.linden.island.stations")
local Walk = require("tests.woodland_walk")
local world = require("engine.world").new(Game.layout)
world.vehicles = require("games.linden.vehicles").new(world)
local targets = require("games.linden.places.woodland")
local Terrain = Game.layout.terrain
local expected = {saege = 4, rast = 9, wabe = 6, farn = 57, quelle = 10}

local function arrivals(t, reachable)
    local visitors = {}
    for id = 1, Game.capacity do
        local p = Game.spawn(id, "Guest")
        if Atlas.targets[t.id] then
            assert(Atlas.targets[t.id] == t and Game.action(world, p, visitors, "travel:" .. t.id), t.id)
            assert(p.yaw == -t.yaw)
        else
            p.x, p.z = arrival(world, t, p, visitors, Game.radius)
        end
        assert(p.x and not world:blocked(p.x, p.z, Game.radius) and world:height(p.x, p.z) > Terrain.sea)
        assert(Lanes.nearest(p.x, p.z) > Game.radius and not world.vehicles:blocked(p.x, p.z, Game.radius))
        for _, other in ipairs(visitors) do
            assert((other.x-p.x)^2 + (other.z-p.z)^2 > (2*Game.radius)^2)
        end
        if id <= 16 then assert(Game.location(world, p) == t.name and reachable(p.x, p.z)) end
        visitors[id] = p
    end
end

-- Exercise each actual seat from the aisle and stand up at the same spot.
local function seats(item, target, reachable, players)
    for _, offset in ipairs(item.shape.seats or {}) do
        local x, z = offset.x or 0, offset.z or 0
        local u = item.x + x*item.c + z*item.s
        local v = item.z - x*item.s + z*item.c
        local p = Game.spawn(#players+1, "Guest")
        local a, b = u+.78*item.s, v+.78*item.c
        local label = item.shape.id .. " at " .. a .. "," .. b
        p.x, p.z = a, b
        players[p.id] = p
        assert(reachable(a, b) and not world:blocked(a, b, Game.radius), label)
        assert(Game.action(world, p, players, "use") and p.state.sitting and p.seatObject == item, label)
        assert(math.abs(p.x-u)+math.abs(p.z-v) < .001, label)
        if item.shape.id == "wald_rangbank" then
            local sx, sz = Walk.point(target, 0, -22)
            local head = {x = p.x, y = item.y+1.23, z = p.z}
            local cast = {x = sx, y = world:height(sx, sz)+1.62, z = sz}
            assert(world:trace(head, cast, .04) == 1, "Blocked view on " .. label)
        end
    end
end

local function stand(players)
    for _, p in ipairs(players) do
        local from = p.standing
        assert(Game.action(world, p, players, "use") and not p.state.sitting)
        assert(p.x == from.x and p.z == from.z and not world:blocked(p.x, p.z, Game.radius))
    end
end

-- The original reserve stays clear all the way to the edges of each clearing.
local function clearing(site)
    local t = site.target
    assert(t.x >= -2330 and t.x <= -450 and t.z >= -2950 and t.z <= 920)
    assert(t.id:match("^[a-z]+$") and math.abs(t.yaw) <= math.pi)
    local buildings = require("games.linden.island.buildings")
    for _, list in ipairs({Atlas.plots, Atlas.stops, Atlas.venues, Atlas.reservations, Stations.list, buildings}) do
        for _, other in ipairs(list) do
            assert(other == t or math.abs(site.x-other.x) > site.rx+(other.w or 80)/2 or
                   math.abs(site.z-other.z) > site.rz+(other.d or 80)/2, t.id.." on "..(other.id or other.kind))
        end
    end
    local floor = world:height(t.x, t.z)
    for x = math.ceil(site.x-site.rx), math.floor(site.x+site.rx) do
        for z = math.ceil(site.z-site.rz), math.floor(site.z+site.rz) do
            local y, surface = Terrain.sample(x, z)
            assert(surface == "town" or surface == "garden", t.id)
            assert(Lanes.nearest(x, z) > 2.6, t.id)
            assert(math.abs(y-floor) < .001 or t.id == "farn" and y > floor and y < floor+.85, t.id)
        end
    end
end

local function check(site)
    local t = site.target
    clearing(site)
    local reachable = Walk.reachable(world, site)
    local players, lights = {}, 0
    for _, item in ipairs(world.objects.all) do
        if math.abs(item.x-site.x) <= site.rx and math.abs(item.z-site.z) <= site.rz then
            assert(item.fixed and not item.index)
            seats(item, t, reachable, players)
            if item.shape.id:match("^wald_") then
                local lod = item.shape.levels
                assert(#lod == 3 and lod[1].triangles > lod[2].triangles and lod[2].triangles > lod[3].triangles)
                for _, level in ipairs(lod) do assert(level.batches == 1) end
            end
        end
    end
    site.lights({light = function(_, x, y, z, radius, colour, power)
        assert(y > world:height(x, z) and radius > 0 and colour and power > 0)
        lights = lights+1
    end})
    assert(#players == expected[t.id] and lights > 0)
    stand(players)
    arrivals(t, reachable)
    Walk.approach(world, t)
    print(("%s: %d seats, %d lights, %d arrivals"):format(t.name, #players, lights, Game.capacity))
end

local ids = {}
assert(#targets == 5 and #world.objects.woodland == #targets)
Walk.trails(world)
for i, site in ipairs(world.objects.woodland) do
    assert(targets[i] == site.target and not ids[site.target.id])
    ids[site.target.id] = true
    check(site)
end
