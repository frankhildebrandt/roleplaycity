local Tiles = {}
Tiles.__index = Tiles

function Tiles.new(grid, scenery)
    return setmetatable({grid = grid, scenery = scenery, loaded = {}, queue = {}}, Tiles)
end

local function level(distance)
    if distance < 38 then return 0 end
    return distance < 81 and 1 or 2
end

-- Keep the previous mesh visible until a replacement is ready.
function Tiles:request(point)
    local grid = self.grid
    local i, j = grid:index(point.x), grid:index(point.z)
    local keep, queue = {}, {}
    for x = i - 3, i + 3 do
        for z = j - 3, j + 3 do
            local cell = grid:get(x, z)
            if cell then
                local dx, dz = cell.x - point.x, cell.z - point.z
                local detail = level(math.max(math.abs(dx), math.abs(dz)))
                local tile = self.loaded[cell.id]
                keep[cell.id] = true
                if not tile or tile.detail ~= detail then
                    queue[#queue + 1] = {cell = cell, detail = detail, distance = dx*dx + dz*dz}
                end
            end
        end
    end
    for id, tile in pairs(self.loaded) do
        if not keep[id] then
            tile.mesh:release()
            self.loaded[id] = nil
        end
    end
    table.sort(queue, function(a, b) return a.distance > b.distance end)
    self.queue, self.x, self.z = queue, point.x, point.z
    grid:prune({point}, 3)
end

function Tiles:update(point, budget)
    if not self.x or (point.x - self.x)^2 + (point.z - self.z)^2 > 4 then self:request(point) end
    local deadline = clock.now() + (budget or 0.003)
    while #self.queue > 0 do
        local tile = table.remove(self.queue)
        local old = self.loaded[tile.cell.id]
        tile.mesh = self.scenery.tile(tile.cell, tile.detail)
        self.loaded[tile.cell.id] = tile
        if old then old.mesh:release() end
        if clock.now() >= deadline then break end
    end
end

return Tiles
