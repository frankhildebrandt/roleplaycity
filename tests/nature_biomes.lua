local Nature = require("games.linden.scenery.nature")
local Ground = require("games.linden.scenery.nature.ground")
local Atlas = require("games.linden.island.atlas")
local Island = require("games.linden.island")
local Terrain = require("games.linden.island.terrain")
local Lanes = require("games.linden.island.lanes")
local World = require("engine.world")
local Mesh = require("tests.nature_mesh")

local function clear() return true end

-- Compare the same candidate points at different elevations, without a renderer.
local function stand(biome, elevation)
    local counts = {trees = 0, fir = 0, species = {}, min = math.huge, max = 0}
    local terrain = {
        sample = function() return elevation, biome end,
        height = function() return elevation end,
    }
    for i = -4, 4 do
        for j = -4, 4 do
            local cell = {i = i, j = j, x = i*48, z = j*48, solids = {}}
            Nature.populate(cell, terrain, clear)
            local trees = 0
            for _, p in ipairs(cell.nature) do
                if p.species then
                    if p.kind == "fir" then counts.fir = counts.fir + 1 end
                    counts.trees = counts.trees + 1
                    counts.species[p.species] = (counts.species[p.species] or 0) + 1
                    trees = trees + 1
                    if biome == "field" then assert(math.abs(p.x - Ground.hedge(p.x, p.z)) < 2.7) end
                end
            end
            counts.min, counts.max = math.min(counts.min, trees), math.max(counts.max, trees)
        end
    end
    return counts
end

local wood, high = stand("forest", 20), stand("forest", 188)
assert(wood.trees > 36 * 81 and wood.max - wood.min > 15)
assert(wood.species.beech and wood.species.birch and wood.species.oak and wood.species.pine)
assert(wood.species.fir and wood.species.spruce and high.fir > wood.fir * 1.25)
local meadow, wet = stand("grass", 12), stand("grass", 1)
assert(meadow.species.lime and meadow.species.oak and meadow.species.birch and meadow.species.pine)
assert(meadow.min == 0 and meadow.max > 10 and meadow.trees < wood.trees / 4)
assert(wet.species.alder + wet.species.birch == wet.trees)
assert(stand("field", 3).trees > 0 and stand("sand", 0).trees == 0)
assert(stand("rock", 240).species.pine and stand("rock", 350).trees == 0)

-- Check the actual island's roads, sites and lot edges, including non-colliding undergrowth.
local objects = {clear = clear}
local island = World.new({size = 48, extent = Atlas.extent, generate = function(cell)
    Island.populate(cell, objects)
end})
local probe, examined = {}, {}
function probe:triangle() end
function probe:grass() end
function probe:fern() end
function probe:tube() end
function probe:still() end
function probe:card() end
function probe:plant(dx, y, dz, h, flex, key)
    local x, z = self.cell.x + dx, self.cell.z + dz
    local _, biome = Terrain.sample(x, z)
    assert(biome ~= "town" and biome ~= "sea")
    -- Only the stems of young trees reach below the ground.
    local below = Terrain.height(x, z) - y
    assert(math.abs(below) < 0.00001 or h < 3.5 and below > 0 and below < 0.4 * h)
    assert(Lanes.nearest(x, z) >= 1.6)
    for _, lot in ipairs(Atlas.plots) do
        assert(math.abs(x-lot.x) > lot.w/2 + 2.5 or math.abs(z-lot.z) > lot.d/2 + 2.5, lot.id)
    end
    return key ~= nil
end

local function check(cell)
    if not cell.nature or examined[cell.id] then return end
    examined[cell.id], probe.cell = true, cell
    Nature.draw(probe, cell, 0)
end

assert(#Atlas.plots == 8)
for _, lot in ipairs(Atlas.plots) do
    local u, v = lot.w/2 + 6, lot.d/2 + 6
    island.grid:visit(lot.x-u, lot.z-v, lot.x+u, lot.z+v, check)
end
for _, list in ipairs({Atlas.stops, Atlas.venues}) do
    for _, site in ipairs(list) do check(island.grid:at(site.x, site.z)) end
end

-- Dense stands from the island survey exercise the worst cases of all three levels.
for _, ij in ipairs({{-47, 17}, {-53, -12}, {8, -119}}) do
    local cell = island.grid:get(ij[1], ij[2])
    for level, limit in ipairs({55000, 11500, 300}) do
        local g = Mesh.new()
        Nature.draw(g, cell, level-1)
        assert(g.triangles < limit and not g.root)
    end
end
