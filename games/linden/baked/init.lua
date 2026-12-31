local Atlas = require("games.linden.island.atlas")
-- The squares of the world that can be baked. Each has a number and a file, and a fixed place for each of its meshes.
-- A release brings one index for each kind of processor and system, because they round a few numbers differently.
local index = ("games/linden/baked/%s-%s.index"):format(jit.os, jit.arch)
local Plan = {index = index, builder = "games.linden.baked.builder", count = 0}
local floor = math.floor
local cell, sizes = 48, {48, 96, 192, 384, 768}
local near, far, lawn = 3, 4, 6
local grids = {}

-- Number the squares of one size that touch a part of the world, column by column.
local function lay(bounds, size)
    local left, top = floor((bounds.left + 24) / size), floor((bounds.top + 24) / size)
    local grid = {size = size, left = left, top = top, first = Plan.count,
                  columns = floor((bounds.right + 24) / size) - left + 1, rows = floor((bounds.bottom + 24) / size) - top + 1}
    Plan.count = Plan.count + grid.columns * grid.rows
    grids[#grids + 1] = grid
    return grid
end

local island, klint = {}, {}
for _, size in ipairs(sizes) do island[size], klint[size] = lay(Atlas.bounds, size), lay(Atlas.klint.bounds, size) end

-- The number of a square by its corner. Out at sea there are none.
local function find(x, z, size)
    local grid = (z > 10000 and klint or island)[size]
    local column, row = (x + 24) / size - grid.left, (z + 24) / size - grid.top
    if column < 0 or row < 0 or column >= grid.columns or row >= grid.rows then return end
    return grid.first + column * grid.rows + row
end

-- The corner and the size of a square.
function Plan.square(block)
    for _, grid in ipairs(grids) do
        local place = block - grid.first
        if place < grid.columns * grid.rows then
            local column = floor(place / grid.rows)
            return (grid.left + column) * grid.size - 24, (grid.top + place - column * grid.rows) * grid.size - 24, grid.size
        end
    end
end

-- The name follows from the place, so a growing map leaves the files of its old parts alone.
function Plan.name(block)
    local x, z, size = Plan.square(block)
    return ("%d/%d/%d"):format(size, x + 24, z + 24)
end

function Plan.tile(item)
    return find(item.cell.x - 24, item.cell.z - 24, cell), item.detail
end

function Plan.patch(patch)
    local part = patch.near and near or (patch.size == cell and far or 0) + (patch.full and 1 or 0)
    return find(patch.x, patch.z, patch.size), part
end

function Plan.lawn(land)
    return find(land.x - 24, land.z - 24, cell), lawn
end

return Plan
