local gutters = require("games.linden.scenery.runoff.gutters")
local spouts = require("games.linden.scenery.runoff.spouts")
-- Rain that runs off: drops below the edges of roofs, see shaders/runoff.vs, and still meshes of the water in gutters and
-- below downpipes. The weather at each place decides in the shader how much of it shows.
local Runoff = {reach = 45}
Runoff.__index = Runoff
local max, abs = math.max, math.abs

function Runoff.new()
    return setmetatable({tiles = {}}, Runoff)
end

local function build(world, cell)
    local g = Geometry.new()
    gutters(g, cell)
    spouts(g, cell, world.terrain.sampler())
    if g:vertexCount() == 0 then return end
    g:upload()
    return g
end

local function release(tile)
    if tile.mesh then tile.mesh:release() end
end

-- How far the camera is from the edge of a tile.
local function distance(cell, eye)
    return max(abs(cell.x - eye.x), abs(cell.z - eye.z)) - 24
end

function Runoff:forget(world, eye)
    for id, tile in pairs(self.tiles) do
        if tile.world ~= world or distance(tile.cell, eye) > 2 * Runoff.reach then
            release(tile)
            self.tiles[id] = nil
        end
    end
end

-- One new tile per frame is enough, the nearest first.
function Runoff:update(world, eye)
    self:forget(world, eye)
    local r, nearest, best = Runoff.reach, nil, nil
    world.grid:visit(eye.x - r, eye.z - r, eye.x + r, eye.z + r, function(cell)
        local tile, away = self.tiles[cell.id], distance(cell, eye)
        if (not tile or tile.cell ~= cell) and (not best or away < best) then nearest, best = cell, away end
    end)
    if not nearest then return end
    if self.tiles[nearest.id] then release(self.tiles[nearest.id]) end
    self.tiles[nearest.id] = {cell = nearest, world = world, mesh = build(world, nearest)}
end

function Runoff:draw(renderer, world, eye, climate)
    if not climate or (climate.snow or 0) > 0 or climate.weather[2] + climate.weather[4] <= 0.001 then return end
    self:update(world, eye)
    for _, tile in pairs(self.tiles) do
        if tile.mesh and distance(tile.cell, eye) < Runoff.reach then renderer:particles(tile.mesh) end
    end
    renderer:runoff()
end

return Runoff
