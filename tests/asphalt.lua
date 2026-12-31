package.path = "./?.lua;./?/init.lua;" .. package.path

local Game = require("games.linden")
local Objects = require("engine.world.objects")
local Atlas = require("games.linden.island.atlas")
local Stations = require("games.linden.island.stations")
local Lanes = require("games.linden.island.lanes")
local Plan = require("games.linden.places.asphalt.plan")
local routes = require("tests.asphalt_routes")
local access = require("tests.asphalt_access")
local world = require("engine.world").new(Game.layout)
local terrain = world.terrain
local player = Game.spawn(1, "Mira")
Game.prepare(world)
Game.updateDoors(world, {player}, 0, Game.radius)

local function assets()
    local models, count = {}, 0
    local pivots = {
        asphalt_ring = .68, asphalt_tribuene = .16, asphalt_grube = -.18,
        asphalt_geruest = .18, asphalt_buehne = .51,
    }
    for _, item in ipairs(world.objects.all) do
        local shape = item.shape
        if shape.id:match("^asphalt_") then
            assert(item.fixed and not item.index)
            local rise = pivots[shape.id]
            if rise then
                assert(math.abs(world:height(item.x, item.z)-item.y+.012-rise) < .001, shape.id)
                pivots[shape.id] = nil
            end
            if not models[shape.id] then
                local levels = shape.levels
                assert(#levels == 3 and levels[1].triangles > levels[2].triangles
                    and levels[2].triangles > levels[3].triangles and levels[3].triangles > 0, shape.id)
                for _, level in ipairs(levels) do assert(level.batches <= 4, shape.id) end
                models[shape.id], count = true, count+1
            end
        end
    end
    assert(count == 36 and not next(pivots))
end

-- Only the front strip of the west-facing bench is clear of the vice, pipes and hammer.
local function workbench(site)
    local x, z = Plan.point(site, 13.72, 16.57)
    local bench
    local tools = {asphalt_nusskasten = false, asphalt_prueflehre = false, asphalt_werkstattlappen = false}
    for _, item in ipairs(world.objects.all) do
        local id = item.shape.id
        local dx, dz = math.abs(item.x-x), math.abs(item.z-z)
        if id == "ganghof_werkbank" and dx+dz < .001 then
            bench = item
        elseif tools[id] ~= nil and dx < .55 and dz < 1.7 then
            assert(not tools[id] and #item.shape.colliders == 0 and item.scale == 1, id)
            assert(item.shape.levels[3].batches == 1, id)
            tools[id] = Objects.volume(item, item.shape.bounds)
        end
    end
    assert(bench and bench.s < -.9999 and math.abs(bench.y-world:height(site.x, site.z)-.012) < .0001)
    local slab = Objects.volume(bench, bench.shape.colliders[1])
    local bevel = .018
    for id, box in pairs(tools) do
        assert(box and math.abs(box.y-slab.y-slab.h) < .0001, id)
        assert(box.x-box.rx > x-slab.rx+bevel and box.x+box.rx < x+.1, id)
        assert(box.z-box.rz > z-.807 and box.z+box.rz < z+slab.rz-bevel, id)
        for other, part in pairs(tools) do
            if other < id then
                assert(part and (math.abs(box.x-part.x) > box.rx+part.rx
                    or math.abs(box.z-part.z) > box.rz+part.rz), id .. " overlaps " .. other)
            end
        end
    end
end

local function surroundings(site)
    local target = site.target
    assert(target.id:match("^[a-z0-9]+$") and #target.id <= 12 and target.description and target.name)
    assert(site.cx-site.rx >= 490 and site.cx+site.rx <= 2200)
    assert(site.cz-site.rz >= -1100 and site.cz+site.rz <= 1000)
    for _, list in ipairs({Atlas.plots, Atlas.venues, Atlas.stops, Stations.list}) do
        for _, other in ipairs(list) do
            if other.id ~= target.id then
                assert(math.abs(site.cx-other.x) > site.rx+14+(other.w or 12)/2
                    or math.abs(site.cz-other.z) > site.rz+14+(other.d or 12)/2, other.name)
            end
        end
    end
    local lights = 0
    for _, place in ipairs(world.objects.places) do
        if place.target == target then
            place.lights({light = function(_, x, y, z, radius, colour, power)
                assert(math.abs(x-place.x) < place.rx and math.abs(z-place.z) < place.rz)
                assert(y > terrain.sea and radius > 0 and colour and power > 0)
                lights = lights+1
            end})
        end
    end
    assert(lights > 0, target.id)
end

-- From the carriageway to the facade, check both sides of the actual paved walk.
local function pavement(site)
    local start = -site.setback-site.road
    assert(Lanes.nearest(Plan.point(site, 0, start)) <= 0, site.target.id)
    for i = -1.5, 1.5, .5 do
        local last
        for d = start, 0, .25 do
            local x, z = Plan.point(site, i, d)
            local h, biome, coast = terrain.sample(x, z)
            assert(biome == "town" and coast > 0 and h > terrain.sea, site.target.id)
            assert(not last or math.abs(h-last) < .05)
            if d <= -1 then assert(not world:blocked(x, z, Game.radius), site.target.id) end
            last = h
        end
    end
    local sample, bare = terrain.sampler(), terrain.sampler(true)
    local base = world:height(site.x, site.z)
    for i = -site.w/2, site.w/2, .5 do
        for d = 0, site.d, .5 do
            local x, z = Plan.point(site, i, d)
            assert(math.abs(bare(x, z)-base) < .001 and math.abs(sample(x, z)-world:height(x, z)) < .001)
            assert(select(2, terrain.sample(x, z)) == "town")
            assert(Game.location(world, {x = x, z = z, state = {}}) == site.target.name)
        end
    end
end

-- Check the public destination, including the first visitor already in the party.
local function arrival(target)
    local party = {player}
    assert(Atlas.targets[target.id] == target)
    for i = 1, Game.capacity do
        local visitor = party[i] or Game.spawn(i, "Gast")
        assert(Game.action(world, visitor, party, "travel:" .. target.id))
        assert(Game.location(world, visitor) == target.name and visitor.yaw == -target.yaw)
        assert(Lanes.nearest(visitor.x, visitor.z) > Game.radius)
        assert(select(2, terrain.sample(visitor.x, visitor.z)) == "town")
        assert(not world:blocked(visitor.x, visitor.z, Game.radius))
        for _, other in ipairs(party) do
            assert(visitor == other or (visitor.x-other.x)^2+(visitor.z-other.z)^2 > (2*Game.radius)^2)
        end
        party[i] = visitor
    end
end

assets()
assert(#Plan == 5)
for _, site in ipairs(Plan) do
    if site.target.id == "tiefgang" then workbench(site) end
    surroundings(site)
    pavement(site)
    arrival(site.target)
    routes(world, site, player)
    access(world, site, player)
end
