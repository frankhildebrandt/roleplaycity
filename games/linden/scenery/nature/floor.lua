local Species = require("games.linden.scenery.nature.species")
local Floor = {}
Floor.__index = Floor
local floor, min, max = math.floor, math.min, math.max
-- One tile has a vertex every two metres. A crown can reach over the edge into the next tile.
local size, step, side, most = 48, 2, 24, 256

-- What falls from the trees onto the ground. Vegetate returns the plants of a tile, also of one that nobody has visited.
function Floor.new(vegetate)
    return setmetatable({vegetate = vegetate, plants = {}, tiles = {}, count = 0}, Floor)
end

local function remember(self, list, i, j, make)
    local key = i .. "/" .. j
    if not list[key] then
        if self.count >= most then self.plants, self.tiles, self.count, list = {}, {}, 0, {} end
        list[key], self.count = make(self, i, j), self.count + 1
    end
    return list[key]
end

local function plants(self, i, j)
    return self.vegetate({i = i, j = j, x = i * size, z = j * size, solids = {}})
end

-- Needles and leaves lie below the whole crown and thin out beyond it.
local function drop(tile, tree, x, z)
    local form = Species[tree.species]
    local reach, list = tree.h * form.radius, form.kind == "fir" and tile.needles or tile.leaves
    local wide = 1.5 * reach
    for row = max(0, math.ceil((tree.z - z - wide) / step)), min(side - 1, floor((tree.z - z + wide) / step)) do
        for column = max(0, math.ceil((tree.x - x - wide) / step)), min(side - 1, floor((tree.x - x + wide) / step)) do
            local away = math.sqrt((x + column * step - tree.x)^2 + (z + row * step - tree.z)^2) / reach
            local k = row * side + column
            list[k] = max(list[k] or 0, min(1, (1.5 - away) / 0.7))
        end
    end
end

local function litter(self, i, j)
    local tile = {needles = {}, leaves = {}}
    for a = i - 1, i + 1 do
        for b = j - 1, j + 1 do
            for _, tree in ipairs(remember(self, self.plants, a, b, plants)) do
                if tree.species then drop(tile, tree, i * size - size / 2, j * size - size / 2) end
            end
        end
    end
    return tile
end

-- The kind of ground below the crowns at the nearest vertex and how much it covers what grows there otherwise.
function Floor:below(x, z, biome)
    if biome ~= "forest" and biome ~= "grass" then return end
    local column, row = floor(x / step + 0.5) + side / 2, floor(z / step + 0.5) + side / 2
    local i, j = floor(column / side), floor(row / side)
    local tile = remember(self, self.tiles, i, j, litter)
    local k = (row - j * side) * side + column - i * side
    local needles, leaves = tile.needles[k] or 0, tile.leaves[k] or 0
    local share = max(needles, leaves) * (biome == "forest" and 1 or 0.75)
    if share > 0 then return needles >= leaves and "needles" or "leaves", share end
end

return Floor
