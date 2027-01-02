local Rain = require("games.linden.scenery.rain")
local Wind = require("games.linden.environment.wind")
local Terrain = require("games.linden.island.terrain")
local Alleys = require("games.linden.island.alleys")
local Crowns = require("games.linden.scenery.drift.crowns")
local Path = require("games.linden.scenery.drift.path")
local Drift = {reach = 40, budget = 200}
Drift.__index = Drift
local floor, max, abs = math.floor, math.max, math.abs
local leaf, paper, mote = 1, 2, 3
local perTree, spacing, meadow = 8, 1.5, {grass = true, forest = true, field = true}
local papers = {0xe9e4d6, 0xd8cdb4, 0xcfd6d8}
local autumn = {
    lime = {0xb9a640, 0x98973f, 0xa8803a}, oak = {0x8a5f33, 0xa0713a, 0x7b6a35},
    birch = {0xd2b445, 0xbfae4c, 0xa9a347}, beech = {0xa8623a, 0xb98242, 0x8c5535},
    alder = {0x6f7a3a, 0x87803d, 0x80663a}, zelkova = {0xa8763a, 0x8f6a35, 0x93803c},
    plane = {0x9a7a42, 0x86693a, 0x8d8644}, locust = {0xc9a93f, 0xb39a45, 0x9c9040},
    ginkgo = {0xd6b83c, 0xc4ab45, 0xa8a04a},
}

function Drift.new()
    return setmetatable({tiles = {}}, Drift)
end

local function random(x, z, n)
    return (math.sin(x * 13.523 + z * 54.391 + n * 79.213) * 43758.5453) % 1
end

local function pick(list, roll) return list[floor(roll * #list) + 1] end

-- The height of the ground if a place lies in the open and above the water.
local function open(surface, x, z)
    local y = surface(x, z)
    if y < Terrain.height(x, z) + 0.25 and y > Terrain.level(x, z) + 0.02 then return y end
end

-- Leaves let go in the lower half of a crown and land beside the trunk.
local function leaves(g, cell, surface)
    Crowns(cell, function(x, z, h, form)
        for n = 1, perTree do
            local turn, r = random(x, z, n) * 2 * math.pi, h * form.radius * math.sqrt(random(x, z, n + 10))
            local fall = h * (form.base + 0.3 * random(x, z, n + 20))
            local u = x + r * math.cos(turn) + Wind.x * Path.lean * fall
            local v = z + r * math.sin(turn) + Wind.z * Path.lean * fall
            local y = open(surface, u, v)
            if y and Path.falls(surface, u, y, v, fall) then
                local run, rise = Path.along(surface, u, y, v, 8)
                local color = pick(autumn[form.name], random(x, z, n + 40))
                g:drift(u, y, v, fall, run, rise, random(x, z, n + 30), leaf, color)
            end
        end
    end)
end

-- Lanes between houses, not the paths through front gardens.
local function inLane(x, z)
    for _, strip in ipairs(Alleys.tiles:at(x + 24, z + 24) or {}) do
        if strip.kind == "lane" and x > strip.x1 and x < strip.x2 and z > strip.z1 and z < strip.z2 then return true end
    end
end

-- The chance that paper lies at a place: often in an alley, now and then on the quay and in the streets of Klint, where
-- the poorer blocks are swept less.
local function untidy(cell, x, z)
    if inLane(x, z) then return 0.3 end
    if cell.quay then return 0.03 end
    if not cell.klint or cell.style == "park" then return 0 end
    return cell.grit and 0.04 or 0.015
end

local function litter(g, cell, surface)
    for i = cell.x - 22, cell.x + 22, 4 do
        for j = cell.z - 22, cell.z + 22, 4 do
            local x, z, roll = i + 4 * random(i, j, 1) - 2, j + 4 * random(i, j, 2) - 2, random(i, j, 3)
            if roll < untidy(cell, x, z) then
                local y = open(surface, x, z)
                local run, rise = 0, 0
                if y then run, rise = Path.along(surface, x, y, z, 12) end
                local color = pick(papers, random(i, j, 5))
                if run >= 1 then g:drift(x, y, z, 0, run, rise, random(i, j, 4), paper, color) end
            end
        end
    end
end

-- Pollen and dust hang over meadows, fields and the floor of the forest.
local function pollen(g, cell, surface)
    if not cell.nature then return end
    for i = cell.x - 23.5, cell.x + 23.5, spacing do
        for j = cell.z - 23.5, cell.z + 23.5, spacing do
            local x, z = i + random(i, j, 1), j + random(i, j, 2)
            local _, biome = Terrain.sample(x, z)
            local y = meadow[biome] and open(surface, x, z)
            if y then
                local run, rise = Path.along(surface, x, y, z, 2)
                for n = 3, 5 do
                    g:drift(x, y, z, 0.3 + 2.6 * random(i, j, n), run, rise, random(i, j, n + 3), mote, 0xf2e3a8)
                end
            end
        end
    end
end

-- Looking up the ground takes a while, so a tile grows over several frames. It depends on nothing but its place.
local function grow(world, cell)
    return coroutine.wrap(function()
        local g, calls = Geometry.new(), 0
        local sample = world.terrain and world.terrain.sampler and world.terrain.sampler()
        local function surface(x, z)
            calls = calls + 1
            if calls % Drift.budget == 0 then coroutine.yield() end
            return Rain.surface(world, x, z, sample)
        end
        leaves(g, cell, surface)
        litter(g, cell, surface)
        pollen(g, cell, surface)
        if g:vertexCount() == 0 then return true end
        g:upload()
        return true, g
    end)
end

-- How far the camera is from the edge of a tile.
local function distance(cell, eye)
    return max(abs(cell.x - eye.x), abs(cell.z - eye.z)) - 24
end

local function release(tile)
    if tile.mesh then tile.mesh:release() end
end

-- The nearest tile that is still missing.
local function missing(self, grid, eye)
    local nearest, best
    grid:visit(eye.x - Drift.reach, eye.z - Drift.reach, eye.x + Drift.reach, eye.z + Drift.reach, function(cell)
        local tile, away = self.tiles[cell.id], distance(cell, eye)
        local wanted = not tile or tile.cell ~= cell
        if wanted and (not best or away < best) then nearest, best = cell, away end
    end)
    return nearest
end

function Drift:update(world, eye)
    for id, tile in pairs(self.tiles) do
        if tile.world ~= world or distance(tile.cell, eye) > 2 * Drift.reach then
            release(tile)
            self.tiles[id] = nil
        end
    end
    if self.work and self.work.world ~= world then self.work = nil end
    if not self.work then
        local cell = missing(self, world.grid, eye)
        if not cell then return end
        self.work = {cell = cell, world = world, grow = grow(world, cell)}
    end
    local work = self.work
    local done, mesh = work.grow()
    if not done then return end
    if self.tiles[work.cell.id] then release(self.tiles[work.cell.id]) end
    self.tiles[work.cell.id], self.work = {cell = work.cell, world = world, mesh = mesh}, nil
end

function Drift:draw(renderer, world, eye)
    self:update(world, eye)
    for _, tile in pairs(self.tiles) do
        if tile.mesh and distance(tile.cell, eye) < Drift.reach then renderer:particles(tile.mesh) end
    end
end

return Drift
