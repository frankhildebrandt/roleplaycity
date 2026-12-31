local release = require("engine.client.release_meshes")
local Cache = require("engine.client.mesh_cache")
local drain = require("engine.client.drain")
local Tiles = {}
Tiles.__index = Tiles
local abs, max = math.abs, math.max
local close = {32, 38, 50, 64}
local middle = {60, 81, 105, 132}
local budgetSeconds = {0.001, 0.0015, 0.0015, 0.002}

-- A cell that has changed once no longer matches its baked meshes.
local function shelf(baked, renewed)
    return baked:shelf(function(tile)
        if not renewed[tile.cell.id] then return baked.plan.tile(tile) end
    end)
end

function Tiles.new(grid, scenery, baked)
    local renewed = {}
    return setmetatable({
        cache = scenery.cacheBytes and Cache.new(scenery.cacheBytes),
        shelf = baked and shelf(baked, renewed), renewed = renewed,
        grid = grid, scenery = scenery, loaded = {}, queue = {}, range = 2, detail = 2, lod = 1,
        fades = {}, transition = 0, now = 0,
    }, Tiles)
end

function Tiles:setQuality(range, detail, lod)
    lod = lod or 1
    if self.range == range and self.detail == detail and self.lod == lod then return end
    self.lod = lod
    self.range, self.detail, self.dirty = range, detail, true
end

function Tiles:release()
    release(self.fades)
    self.fades = {}
    release(self.pending, self.loaded)
    release(self.loaded)
    if self.cache then self.cache:clear() end
    self.loaded, self.pending, self.queue, self.cells = {}, nil, {}, nil
    self.batch = nil
    self.x, self.z, self.cx, self.cz, self.synchronized = nil, nil, nil, nil, nil
end

local function retire(self, tile)
    if self.cache and not tile.stale then self.cache:keep(tile) else tile.mesh:release() end
end

-- Something in a cell has changed. Its visible mesh stays until the new one is ready and never comes back.
function Tiles:renew(cell)
    local id = cell.id
    self.renewed[id] = true
    if self.cache then self.cache:forget(cell) end
    for _, tiles in ipairs({self.loaded, self.pending or {}, self.fades}) do
        if tiles[id] then tiles[id].stale = true end
    end
    self.changed = true
end

-- Keep only the previous visible mesh until its last blended frame or a change of footprint.
local function expire(self, now)
    for id, old in pairs(self.fades) do
        if not self.loaded[id] or now - old.start >= old.duration then
            self.fades[id], self.batch = nil, nil
            retire(self, old)
        end
    end
end

-- A horizon publishes the new footprint together with its complementary distant scenery.
function Tiles:publish()
    self.synchronized = true
    if not self.pending then return end
    release(self.loaded, self.pending, nil, self.cache)
    self.loaded, self.pending, self.batch = self.pending, nil, nil
    expire(self, self.now)
end

-- Avoid rebuilding both sides of a grid boundary when walking back and forth.
local function center(grid, value, previous)
    if previous and abs(value - previous) < grid.size / 2 + 4 then return previous end
    return grid:index(value) * grid.size
end

local function selectCells(self, point)
    local grid, radius = self.grid, self.range + 1
    local cx, cz = center(grid, point.x, self.cx), center(grid, point.z, self.cz)
    if cx == self.cx and cz == self.cz and radius == self.radius then return end
    local i, j = grid:index(cx), grid:index(cz)
    local cells, selected = {}, {}
    for x = i - radius, i + radius do
        for z = j - radius, j + radius do
            local cell = grid:get(x, z)
            if cell then
                cells[#cells + 1] = cell
                selected[cell.id] = (self.pending and self.pending[cell.id]) or self.loaded[cell.id]
            end
        end
    end
    release(self.pending, self.loaded, selected, self.cache)
    if self.synchronized then
        self.pending = selected
    else
        release(self.loaded, selected, nil, self.cache)
        self.loaded, self.batch = selected, nil
    end
    self.cells, self.cx, self.cz, self.radius = cells, cx, cz, radius
    grid:prune({{x = cx, z = cz}}, radius)
end

-- Keep the finer mesh for another six metres on the way out.
local function level(distance, detail, tile, lod)
    if distance < close[detail] * lod + (tile and tile.detail == 0 and 6 or 0) then return 0 end
    if distance < middle[detail] * lod + (tile and tile.detail <= 1 and 6 or 0) then return 1 end
    return 2
end

function Tiles:request(point)
    selectCells(self, point)
    local target, queue = self.pending or self.loaded, {}
    for _, cell in ipairs(self.cells) do
        local dx, dz = cell.x - point.x, cell.z - point.z
        local tile = target[cell.id]
        local detail = level(max(abs(dx), abs(dz)), self.detail, not self.dirty and tile, self.lod)
        if not tile or tile.stale or tile.detail ~= detail then
            queue[#queue + 1] = {cell = cell, detail = detail, distance = dx*dx + dz*dz}
        end
    end
    table.sort(queue, function(a, b) return a.distance > b.distance end)
    self.queue, self.x, self.z, self.dirty, self.changed = queue, point.x, point.z, false, false
    if self.shelf then self.shelf:retain(queue) end
end

-- The mesh of a tile from memory, from the disk or fresh from the generator. Nothing while the disk is busy with it,
-- unless it is needed now.
local function obtain(self, tile, now)
    local mesh = self.cache and self.cache:take(tile) or self.shelf and self.shelf:mesh(tile, now)
    if mesh ~= "waiting" then return mesh or self.scenery.tile(tile.cell, tile.detail) end
end

-- Put a tile in its place and fade out the one before. False if its mesh is not there yet.
local function place(self, tile, now, fade)
    local target, id = self.pending or self.loaded, tile.cell.id
    local old, previous, start = target[id], self.fades[id], self.now
    if previous and previous.detail == tile.detail and not previous.stale then
        tile.mesh = previous.mesh
        start = self.now - (1 - (self.now - previous.start) / previous.duration) * self.transition
    else
        tile.mesh = obtain(self, tile, now)
        if not tile.mesh then return false end
        if previous then retire(self, previous) end
    end
    self.fades[id] = nil
    local visible = old and self.loaded[id] == old
    target[id], self.batch = tile, nil
    if visible then self.loaded[id] = tile end
    if visible and fade and not old.stale then
        old.start, old.duration = start, self.transition
        self.fades[id] = old
    elseif old then
        retire(self, old)
    end
    return true
end

-- Include cell generation in the budget shared with the horizon and upcoming object materials.
function Tiles:update(point, budget, warmup, loading)
    self.now = clock.now()
    local fade = not warmup and self.transition > 0
    expire(self, fade and self.now or math.huge)
    local deadline = self.now + (budget or budgetSeconds[self.detail])
    if self.dirty or self.changed or not self.x or (point.x - self.x)^2 + (point.z - self.z)^2 > 4 then
        self:request(point)
    end
    if #self.queue > 0 then
        drain(self.queue, self.shelf, self.cache, warmup, deadline, function(tile, now)
            local placed = place(self, tile, now, fade)
            if placed and loading then loading:pulse() end
            return placed
        end)
    end
    return deadline
end

-- Cache the exact order for repeated shadow and colour passes until a tile changes.
function Tiles:view()
    if self.batch then return self.batch end
    local batch = {meshes = TerrainBatch.new(), doors = {}, labels = {}}
    local index = 0
    for _, tile in pairs(self.loaded) do
        index = index + 1
        local cell = tile.cell
        for _, door in ipairs(cell.doors) do
            if not door.object then
                batch.doors[index] = cell.doors
                break
            end
        end
        batch.meshes:tile(tile.mesh, cell.x, cell.z, tile.detail ~= 2, batch.doors[index] ~= nil)
        local old = self.fades[cell.id]
        if old then batch.meshes:fade(old.mesh, old.start, old.duration, tile.detail < old.detail) end
        if tile.detail <= (self.scenery.labelDetail and self.scenery.labelDetail(cell) or 0) then
            batch.labels[#batch.labels + 1] = cell
        end
    end
    self.batch = batch
    return batch
end

return Tiles
