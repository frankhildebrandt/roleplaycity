package.path = "./?.lua;./?/init.lua;" .. package.path

local Game = require("games.linden")
local Atlas = require("games.linden.island.atlas")
local arrival = require("games.linden.island.arrival")
local buildings = require("games.linden.island.buildings")
local targets = require("games.linden.places.stories")
local plans = require("games.linden.places.stories.sites")
local routes = require("tests.stories_routes")
local walk = require("tests.stories_walk")
local objects = require("games.linden.placements")({})
local world = require("engine.world").new(Game.layout.withObjects(objects))

-- Test the same arrival allocator even when running the five sites before their map release.
local function crowd(t)
    local players = {}
    local registered = Atlas.targets[t.id]
    for id = 1, Game.capacity do
        local p = Game.spawn(id, "Gast")
        if registered then
            assert(Game.action(world, p, players, "travel:" .. t.id), t.id)
            assert(p.yaw == -t.yaw)
        else
            p.x, p.z = arrival(world, t, p, players, Game.radius)
        end
        assert(p.x and not world:blocked(p.x, p.z, Game.radius), t.name)
        assert(world:height(p.x, p.z) > world.terrain.sea+.18, t.id)
        assert(math.abs(p.x-t.x) < 11 and math.abs(p.z-t.z) < 11)
        if id <= 16 then assert(Game.location(world, p) == t.name, t.id) end
        for _, other in ipairs(players) do
            assert((p.x-other.x)^2 + (p.z-other.z)^2 > (2*Game.radius)^2, t.id)
        end
        players[id] = p
    end
end

local function ground(t, site)
    local y = world:height(site.x, site.z)
    for x = site.x-site.rx, site.x+site.rx do
        for z = site.z-site.rz, site.z+site.rz do
            assert(math.abs(world:height(x, z)-y) < .001, "Uneven ground at " .. t.id)
            assert(not objects:clear(x, z, .1), "Unreserved vegetation at " .. t.id)
        end
    end
    for _, list in ipairs({Atlas.plots, buildings, objects.venues}) do
        for _, other in ipairs(list) do
            assert(math.abs(site.x-other.x) > site.rx+(other.rx or other.w/2)
                or math.abs(site.z-other.z) > site.rz+(other.rz or other.d/2), "Overlap at " .. t.id)
        end
    end
    for _, other in pairs(Atlas.targets) do
        if other.id ~= t.id then
            assert(math.abs(site.x-other.x) > site.rx+4 or math.abs(site.z-other.z) > site.rz+4, other.id)
        end
    end
end

local function models()
    local found, count = {}, 0
    for _, item in ipairs(objects.all) do
        local shape = item.shape
        if shape.id:match("^story_") then
            assert(item.fixed and not item.index)
            if not found[shape.id] then
                local levels = shape.levels
                assert(#levels == 3 and levels[1].triangles > levels[2].triangles
                    and levels[2].triangles > levels[3].triangles and levels[3].triangles > 0, shape.id)
                for _, lod in ipairs(levels) do assert(lod.batches <= 2, shape.id) end
                found[shape.id], count = true, count+1
            end
        end
    end
    assert(count >= 50)
    return count
end

local seen = {}
assert(#targets == 5)
for _, target in ipairs(targets) do
    assert(target.id:match("^[a-z0-9]+$") and not seen[target.id])
    assert(target.name ~= "" and target.description ~= "" and math.abs(target.yaw) <= math.pi)
    assert(target.x^2 + target.z^2 > 600^2)
    seen[target.id] = true
    local site = assert(plans[target.id])
    ground(target, site)
    crowd(target)
    routes(world, target, site)
    walk(world, target, site, 0)
    if target.id == "bogen" then walk(world, target, site, 1) end
end
print(("%d models, %d dry arrivals, all five approaches clear"):format(models(), #targets*Game.capacity))
