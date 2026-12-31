local Game = require("games.linden")
local Atlas = require("games.linden.island.atlas")
local Lanes = require("games.linden.island.lanes")
local Stations = require("games.linden.island.stations")
local Walk = require("tests.woodland_walk")
local world = require("engine.world").new(Game.layout)
world.vehicles = require("games.linden.vehicles").new(world)
local targets = require("games.linden.places.woodland")
local Terrain = Game.layout.terrain
local expected = {saege = 4, rast = 9, wabe = 6, farn = 57, quelle = 10}
local millParts = {wald_halle = 1, wald_gatter = 1, wald_rundholz = 6, wald_abscheider = 1, baudi_haus_lichtband = 4}
local sightlines = 0

-- At end-cap height the brace leaves 5.505 m to the centreline. The trolley occupies the inner 260 mm.
local function millLight(item, target)
    local hx, hz = Walk.point(target, 0, -12)
    local dx, dz = item.x-hx, item.z-hz
    local c, s = math.cos(target.yaw), math.sin(target.yaw)
    local x, z = math.abs(dx*c+dz*s), dz*c-dx*s
    local box = item.shape.bounds
    assert(item.scale == 1 and math.cos(item.yaw+target.yaw) > .999999)
    assert(x-box.w/2 > .265 and x+box.w/2 < 5.5, "Mill light hits trolley or brace")
    local overlap = item.y-world:height(hx, hz)+box.y+box.h/2-4.785
    assert(math.min(math.abs(z+4), math.abs(z+12)) < .03 and overlap > .004 and overlap < .01,
        "Mill light hangers miss the tie beam")
end

-- Stop at the ladder shoes while keeping both sides and the passage to the hall open.
local function ladder(item)
    local function point(x, z, y)
        return {x = item.x+x*item.c+z*item.s, z = item.z-x*item.s+z*item.c, y = item.y+(y or 0)}
    end
    for _, x in ipairs({-.296, 0, .296}) do
        local p = point(x, 2.42)
        for _ = 1, 80 do world:move(p, -.01*item.s, -.01*item.c, Game.radius) end
        local gap = (p.x-item.x)*item.s+(p.z-item.z)*item.c-1.78-Game.radius
        assert(gap >= -.0001 and gap < .0101, "Collector ladder contact")
    end
    for side = -1, 1, 2 do
        local p = point(side*.70, 1.72)
        assert(not world:blocked(p.x, p.z, Game.radius), "Collector side blocked")
    end
    local p, goal = point(2.15, -4), point(2.15, 4)
    world:move(p, goal.x-p.x, goal.z-p.z, Game.radius)
    assert(math.abs(p.x-goal.x)+math.abs(p.z-goal.z) < .001, "Collector passage blocked")
    assert(world:trace(point(.296, 2.42, 10.42), point(.296, 1.5, 10.42)) < 1)
    assert(world:trace(point(.296, 2.42, 10.43), point(.296, 1.5, 10.43)) == 1)
end

-- Check the saw against its floor marks and the timber supports against the yard.
local function mill(item, target)
    local id, box = item.shape.id, item.shape.bounds
    if not millParts[id] then return end
    millParts[id] = millParts[id]-1
    if id == "baudi_haus_lichtband" then return millLight(item, target) end
    if id == "wald_abscheider" then return ladder(item) end
    local bottom = item.y + (box.y-box.h/2)*item.scale
    local floor = world:height(item.x, item.z)
    if id ~= "wald_rundholz" then
        local saw = id == "wald_gatter"
        local x, z = Walk.point(target, saw and 3.2 or 0, saw and -20 or -12)
        assert(math.abs(item.x-x)+math.abs(item.z-z) < .001 and item.scale == 1, id)
        assert(math.cos(item.yaw+target.yaw) > .999999, id)
        if saw then floor = floor + .024 end
    end
    assert(math.abs(bottom-floor) < .001, id)
    assert(world:blocked(item.x, item.z, Game.radius) == (id ~= "wald_halle"), id)
end

-- Check all four corners of each cast foot against the actual slope of its row.
local function benchFeet(item)
    local box = item.shape.bounds
    local bottom = item.y + (box.y-box.h/2)*item.scale
    for _, x in ipairs({-.8135, -.6625, .6625, .8135}) do
        for _, z in ipairs({-.2285, .2285}) do
            local u = item.x + x*item.c + z*item.s
            local v = item.z - x*item.s + z*item.c
            assert(bottom <= world:height(u, v), "Unsupported bench at " .. u .. "," .. v)
        end
    end
end

local function arrivals(t, reachable)
    local visitors = {}
    for id = 1, Game.capacity do
        local p = Game.spawn(id, "Guest")
        assert(Atlas.targets[t.id] == t and Game.action(world, p, visitors, "travel:" .. t.id), t.id)
        assert(p.yaw == -t.yaw)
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
            assert(math.abs(math.abs(x)-.485) < .001 and math.abs(z-.062) < .001, label)
            local sx, sz = Walk.point(target, 0, -22)
            local head = {x = p.x, y = item.y+1.23, z = p.z}
            local cast = {x = sx, y = world:height(sx, sz)+1.62, z = sz}
            assert(world:trace(head, cast, .04) == 1, "Blocked view on " .. label)
            sightlines = sightlines+1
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
            if t.id == "saege" then mill(item, t) end
            if item.shape.id == "wald_rangbank" then benchFeet(item) end
            seats(item, t, reachable, players)
            if item.shape.id:match("^wald_") then
                local lod = item.shape.levels
                assert(#lod == 3 and lod[1].triangles > lod[2].triangles and lod[2].triangles > lod[3].triangles)
                for _, level in ipairs(lod) do assert(level.batches == 1 and level.triangles > 0) end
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
assert(#targets == 5)
Walk.trails(world)
for i, site in ipairs(require("tests.place_sites")(world, targets)) do
    assert(targets[i] == site.target and not ids[site.target.id])
    ids[site.target.id] = true
    check(site)
end
for id, missing in pairs(millParts) do assert(missing == 0, id) end
assert(sightlines == 56)
