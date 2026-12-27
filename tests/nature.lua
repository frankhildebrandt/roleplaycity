local Nature = require("games.linden.scenery.nature.init")
local Trees = require("games.linden.scenery.nature.trees")
local Ground = require("games.linden.scenery.nature.ground")
local World = require("engine.world.init")

-- Mirror the native tube caps and oval bands without requiring a graphics context.
local Mesh = {}
Mesh.__index = Mesh

local function mesh()
    return setmetatable({triangles = 0, top = -math.huge, bottom = math.huge, radius = 0, sum = 0}, Mesh)
end

function Mesh:point(x, y, z, radius)
    assert(math.abs(x) < 100 and math.abs(y) < 500 and math.abs(z) < 100)
    self.radius = math.max(self.radius, math.sqrt(x*x + z*z) + (radius or 0))
    self.bottom, self.top = math.min(self.bottom, y), math.max(self.top, y)
    self.sum = self.sum + x * 3 + y * 5 + z * 7
end

function Mesh:triangle(x, y, z, u, v, w, a, b, c, color)
    assert(color)
    self:point(x, y, z)
    self:point(u, v, w)
    self:point(a, b, c)
    self.triangles = self.triangles + 1
end

function Mesh:tube(x, y, z, u, v, w, base, tip, sides, color)
    assert(color and sides >= 3 and base >= 0 and tip >= 0)
    self:point(x, y, z, base)
    self:point(u, v, w, tip)
    self.triangles = self.triangles + sides * ((base > 0 and 2 or 0) + (tip > 0 and 2 or 0))
end

function Mesh:oval(x, y, z, w, h, d, sides, color)
    assert(color and sides >= 4 and w > 0 and h > 0 and d > 0)
    self:point(x, y - h, z)
    self:point(x, y + h, z, math.max(w, d))
    self.triangles = self.triangles + 2 * sides * (math.floor(sides / 2) - 1)
end

-- Bounds must fit the area reserved by populate, even for leaning or asymmetric crowns.
local function checkPlant(plant, radius)
    local draw = Trees[plant.kind] or Ground[plant.kind]
    local levels = {}
    for detail = 0, 2 do
        local g = mesh()
        draw(g, 0, 0, 0, plant, detail)
        assert(g.bottom < 0 and math.abs(g.top - plant.h) < 0.001, plant.kind)
        assert(g.radius <= radius + 0.001, plant.kind)
        levels[detail] = g.triangles
    end
    assert(levels[0] > 3 * levels[1] and levels[1] > levels[2])
    assert(levels[0] <= 2100 and levels[1] <= 220 and levels[2] <= 32)
end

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
    local g = mesh()
    Nature.draw(g, cell, detail)
    return g
end

local seen = {}
for _, biome in ipairs({"forest", "rock", "grass", "sand", "field"}) do
    local island = world(biome, true)
    local cell = island.grid:get(-7, 7)
    local near, middle, far = tile(cell, 0), tile(cell, 1), tile(cell, 2)
    assert(near.triangles < 55000 and middle.triangles < 6800 and far.triangles < 1200)
    assert(near.triangles > middle.triangles and middle.triangles >= far.triangles)
    assert(#cell.solids == #cell.nature)
    for i, plant in ipairs(cell.nature) do
        assert(cell.solids[i] == plant and island:blocked(plant.x, plant.z, 0.32))
        if plant.kind ~= "bale" then
            local radius = plant.kind == "boulder" and plant.w * 0.7 or plant.h * (plant.kind == "fir" and 0.19 or 0.32)
            checkPlant(plant, radius)
            seen[plant.kind] = true
        end
    end
    island.grid:prune({}, 0)
    local reloaded = tile(island.grid:get(-7, 7), 0)
    assert(near.triangles == reloaded.triangles and math.abs(near.sum - reloaded.sum) < 0.0001)
    assert(tile(world(biome, false).grid:get(0, 0), 0).triangles == 0)
end
assert(seen.fir and seen.broadleaf and seen.boulder)
