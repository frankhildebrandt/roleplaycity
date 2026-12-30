if not ... then package.path = "./?/init.lua;" .. package.path end

local Nature = require("games.linden.scenery.nature")
local Ground = require("games.linden.scenery.nature.ground")
local World = require("engine.world")
local Mesh = require("tests.nature_mesh")

local function world(biome, allowed)
    local terrain = {
        sample = function() return 0, biome end,
        height = function(x, z) return (x - z) * 0.08 end,
    }
    return World.new({size = 48, extent = 100, generate = function(cell)
        Nature.populate(cell, terrain, function() return allowed end)
    end})
end

local function tile(cell, detail)
    local g = Mesh.new()
    Nature.draw(g, cell, detail)
    assert(not g.root, "Plant anchor leaked into the next object")
    for _, root in ipairs(g.roots) do
        assert(math.abs(root.x) <= 24 and math.abs(root.z) <= 24)
        -- Only the stems of young trees reach below the ground.
        local below = cell.nature.terrain.height(cell.x + root.x, cell.z + root.z) - root.y
        assert(below == 0 or root.h < 3.5 and below > 0 and below < 0.4 * root.h)
    end
    return g
end

-- Rebuilding a tile may remove fine detail, but a surviving plant must never move.
local function sameRoots(near, coarse)
    local i = 0
    for _, p in ipairs(coarse.roots) do
        repeat
            i = i + 1
            assert(near.roots[i], "Unexpected plant in a lower LOD")
        until near.roots[i].x == p.x and near.roots[i].z == p.z
        local q = near.roots[i]
        assert(q.y == p.y and q.h == p.h and (p.card or q.flex == p.flex) and q.yaw == p.yaw)
    end
end

local function boulder(plant)
    local levels = {}
    for detail = 0, 2 do
        local g = Mesh.new()
        Ground.boulder(g, 0, 0, 0, plant, detail)
        assert(g.bottom < 0 and math.abs(g.top - plant.h) < 0.001)
        assert(g.radius <= plant.w * 0.7 + 0.001 and #g.roots == 0)
        levels[detail] = g.triangles
    end
    assert(levels[0] > 3 * levels[1] and levels[1] > levels[2])
    assert(levels[0] <= 150 and levels[1] <= 40 and levels[2] <= 24)
end

local seen = {}
for _, biome in ipairs({"forest", "rock", "grass", "sand", "field"}) do
    local island = world(biome, true)
    local cell = island.grid:get(-7, 7)
    local near, middle, far = tile(cell, 0), tile(cell, 1), tile(cell, 2)
    assert(near.triangles < 55000 and middle.triangles < 10500 and far.triangles < 300)
    assert(near.triangles > middle.triangles and middle.triangles >= far.triangles)
    sameRoots(near, middle)
    sameRoots(middle, far)
    assert(#cell.solids == #cell.nature)
    for i, plant in ipairs(cell.nature) do
        assert(cell.solids[i] == plant and island:blocked(plant.x, plant.z, 0.32))
        assert(math.abs(plant.x-cell.x) + plant.w/2 <= 24 and math.abs(plant.z-cell.z) + plant.d/2 <= 24)
        if plant.kind == "boulder" then boulder(plant) end
        seen[plant.kind] = true
    end
    island.grid:prune({}, 0)
    local reloaded = tile(island.grid:get(-7, 7), 0)
    assert(near.triangles == reloaded.triangles and math.abs(near.sum - reloaded.sum) < 0.0001)
    assert(tile(world(biome, false).grid:get(0, 0), 0).triangles == 0)
end
assert(seen.fir and seen.broadleaf and seen.boulder)
for _, biome in ipairs({"sea", "town"}) do
    assert(tile(world(biome, true).grid:get(0, 0), 0).triangles == 0)
end

require("tests.nature_prototypes")
require("tests.nature_biomes")
require("tests.panorama_ground")
