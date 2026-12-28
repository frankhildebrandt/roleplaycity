local release = require("engine.client.release_meshes")
local Cache = require("engine.client.mesh_cache")
local Tiles = {}
Tiles.__index = Tiles
local abs, max = math.abs, math.max
local close = {32, 38, 50}
local middle = {60, 81, 105}
local budgetSeconds = {0.001, 0.0015, 0.0015}

function Tiles.new(grid, scenery)
    return setmetatable({
        cache = scenery.cacheBytes and Cache.new(scenery.cacheBytes),
        grid = grid, scenery = scenery, loaded = {}, queue = {}, range = 2, detail = 2,
    }, Tiles)
end

function Tiles:setQuality(range, detail)
    if self.range == range and self.detail == detail then return end
    self.range, self.detail, self.dirty = range, detail, true
end

function Tiles:release()
    release(self.pending, self.loaded)
    release(self.loaded)
    if self.cache then self.cache:clear() end
    self.loaded, self.pending, self.queue, self.cells = {}, nil, {}, nil
    self.batch = nil
    self.x, self.z, self.cx, self.cz, self.synchronized = nil, nil, nil, nil, nil
end

-- A horizon publishes the new footprint together with its complementary distant scenery.
function Tiles:publish()
    self.synchronized = true
    if not self.pending then return end
    release(self.loaded, self.pending, nil, self.cache)
    self.loaded, self.pending, self.batch = self.pending, nil, nil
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
local function level(distance, detail, tile)
    if distance < close[detail] + (tile and tile.detail == 0 and 6 or 0) then return 0 end
    if distance < middle[detail] + (tile and tile.detail <= 1 and 6 or 0) then return 1 end
    return 2
end

function Tiles:request(point)
    selectCells(self, point)
    local target, queue = self.pending or self.loaded, {}
    for _, cell in ipairs(self.cells) do
        local dx, dz = cell.x - point.x, cell.z - point.z
        local tile = target[cell.id]
        local detail = level(max(abs(dx), abs(dz)), self.detail, not self.dirty and tile)
        if not tile or tile.detail ~= detail then
            queue[#queue + 1] = {cell = cell, detail = detail, distance = dx*dx + dz*dz}
        end
    end
    table.sort(queue, function(a, b) return a.distance > b.distance end)
    self.queue, self.x, self.z, self.dirty = queue, point.x, point.z, false
end

-- Include cell generation in the budget shared with the horizon and upcoming object materials.
function Tiles:update(point, budget)
    local deadline = clock.now() + (budget or budgetSeconds[self.detail])
    if self.dirty or not self.x or (point.x - self.x)^2 + (point.z - self.z)^2 > 4 then
        self:request(point)
    end
    local target = self.pending or self.loaded
    while #self.queue > 0 do
        local tile = table.remove(self.queue)
        local id = tile.cell.id
        local old = target[id]
        tile.mesh = self.cache and self.cache:take(tile) or self.scenery.tile(tile.cell, tile.detail)
        target[id], self.batch = tile, nil
        if old and self.loaded[id] == old then self.loaded[id] = tile end
        if old then
            if self.cache then self.cache:keep(old) else old.mesh:release() end
        end
        if clock.now() >= deadline then break end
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
        if tile.detail <= (self.scenery.labelDetail and self.scenery.labelDetail(cell) or 0) then
            batch.labels[#batch.labels + 1] = cell
        end
    end
    self.batch = batch
    return batch
end

return Tiles
