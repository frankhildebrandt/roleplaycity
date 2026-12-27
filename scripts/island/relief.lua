local terrain = require("games.linden.island.terrain")
local bounds = require("games.linden.island.atlas").bounds
local step = 16
local width = math.ceil((bounds.right - bounds.left) / step) + 1
local height = math.ceil((bounds.bottom - bounds.top) / step) + 1

-- Trace directed edges of a marching-squares mask. A shared edge has the same
-- integer ID on both sides, so adjacent cells cannot leave hairline cracks.
local east, south = 3, 2 * width
local paths = {
    {1, 0}, {0, east}, {1, east}, {east, south}, {1, 0, east, south},
    {0, south}, {1, south}, {south, 1}, {south, 0}, {0, east, south, 1},
    {south, east}, {east, 1}, {east, 0}, {0, 1},
}

local function contours(grid, level)
    local links, edges = {}, {}
    for row = 0, height - 2 do
        for i = row * width, (row + 1) * width - 2 do
            local mask = (grid[i] >= level and 1 or 0) + (grid[i + 1] >= level and 2 or 0)
                       + (grid[i + width + 1] >= level and 4 or 0) + (grid[i + width] >= level and 8 or 0)
            local path = paths[mask]
            if path then
                for j = 1, #path, 2 do
                    local edge = 2 * i + path[j]
                    edges[#edges + 1] = edge
                    links[edge] = 2 * i + path[j + 1]
                end
            end
        end
    end
    local output = {}
    for _, first in ipairs(edges) do
        if links[first] then
            local edge = first
            output[#output + 1] = "M"
            repeat
                local i, vertical = math.floor(edge / 2), edge % 2 == 1
                local a, b = grid[i], grid[i + (vertical and width or 1)]
                local t = (level - a) / (b - a)
                local x = bounds.left + (i % width + (vertical and 0 or t)) * step
                local z = bounds.top + (math.floor(i / width) + (vertical and t or 0)) * step
                output[#output + 1] = ("%.0f %.0f "):format(x, z)
                links[edge], edge = nil, assert(links[edge], "Open contour at map boundary")
            until edge == first
            output[#output + 1] = "Z"
        end
    end
    return table.concat(output)
end

-- Sample the game once. Shaded relief uses the local slope towards a north-west light.
local function sample()
    local ground, elevation, slope, highest = {}, {}, {}, 0
    for i = 0, width * height - 1 do
        local x, z = bounds.left + i % width * step, bounds.top + math.floor(i / width) * step
        local y, biome = terrain.sample(x, z)
        ground[i], elevation[i] = biome, math.max(0, y - terrain.sea)
        highest = math.max(highest, elevation[i])
    end
    for i = 0, width * height - 1 do
        slope[i] = ground[i] == "sea" and 0 or
            (elevation[i + 1] - elevation[i - 1] + elevation[i + width] - elevation[i - width]) / (2 * step)
    end
    return ground, elevation, slope, highest
end

return function()
    local ground, elevation, slope, highest = sample()
    local output, mask = {}, {}
    local function draw(class, path)
        output[#output + 1] = ('<path class="%s" d="%s"/>'):format(class, path)
    end
    for _, biome in ipairs({"field", "forest", "rock", "town", "sand"}) do
        for i = 0, width * height - 1 do mask[i] = ground[i] == biome and 1 or 0 end
        draw(biome, contours(mask, 0.5))
    end
    for level = 25, highest, 25 do
        draw(level % 100 == 0 and "major" or "minor", contours(elevation, level))
    end
    for _, sign in ipairs({1, -1}) do
        for i = 0, width * height - 1 do mask[i] = slope[i] * sign end
        for _, threshold in ipairs({0.07, 0.18, 0.32, 0.49, 0.74}) do
            draw(sign > 0 and "lit" or "shade", contours(mask, threshold))
        end
    end
    return table.concat(output, "\n")
end
