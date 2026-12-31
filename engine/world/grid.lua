local Grid = {}
Grid.__index = Grid

function Grid.new(size, extent, generate)
    return setmetatable({
        size = size, extent = extent, generate = generate, cache = {},
        edge = (extent + 0.5) * size,
    }, Grid)
end

function Grid:index(position)
    return math.floor(position / self.size + 0.5)
end

-- Looking up a tile by its coordinates must not generate the cell.
function Grid:id(i, j)
    if math.abs(i) > self.extent or math.abs(j) > self.extent then return end
    return (j + self.extent) * (2 * self.extent + 1) + (i + self.extent)
end

function Grid:get(i, j)
    local id = self:id(i, j)
    if not id then return end
    if not self.cache[id] then
        local cell = {id = id, i = i, j = j, x = i * self.size, z = j * self.size, solids = {}, doors = {}}
        self.generate(cell)
        self.cache[id] = cell
    end
    return self.cache[id]
end

function Grid:at(x, z)
    return self:get(self:index(x), self:index(z))
end

function Grid:visit(left, top, right, bottom, visit)
    for i = self:index(left), self:index(right) do
        for j = self:index(top), self:index(bottom) do
            local cell = self:get(i, j)
            if cell and visit(cell) then return true end
        end
    end
    return false
end

-- Evict generated data independently of persistent game state.
function Grid:prune(centers, radius)
    local live = {}
    for _, point in pairs(centers) do
        local i, j = self:index(point.x), self:index(point.z)
        for id, cell in pairs(self.cache) do
            if math.abs(cell.i - i) <= radius and math.abs(cell.j - j) <= radius then
                live[id] = cell
            end
        end
    end
    self.cache = live
end

return Grid
