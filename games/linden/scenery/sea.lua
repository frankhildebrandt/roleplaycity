local Terrain = require("games.linden.island.terrain")
local exposure = require("games.linden.island.exposure")
local min, max, sqrt, floor = math.min, math.max, math.sqrt, math.floor
-- Beyond this distance the shore no longer shapes the waves. Swash reaches less than this far inland.
local Sea = {tag = 0x07000000, offshore = 215, inland = 30}

local function byte(value)
    return floor(min(1, max(0, value)) * 255 + 0.5)
end

-- Pack the direction to the shore and the exposure. The shader derives the colour of water itself.
local function pack(dx, dz, open)
    local scale = 0.5 / max(1, sqrt(dx * dx + dz * dz))
    return Sea.tag + byte(0.5 + dx * scale) * 0x10000 + byte(0.5 + dz * scale) * 0x100 + byte(open)
end

-- Cover a terrain patch with water on the same grid, so the sheet follows the beach without gaps.
-- Every vertex carries its signed distance to the shore and the height of the bed below it.
function Sea.patch(g, p, step, n, beds, shores)
    local nearest, lowest = -math.huge, math.huge
    for i = 1, n * n do nearest, lowest = max(nearest, shores[i]), min(lowest, shores[i]) end
    if lowest > 0 or (nearest < -Sea.offshore and not p.near and Terrain.level(p.x,p.z) == Terrain.sea) then return end
    local values, k = {}, 1
    for row = 0, n - 1 do
        for col = 0, n - 1 do
            local i = row * n + col + 1
            local distance = shores[i]
            local x, z = p.x + col * step, p.z + row * step
            local dx, dz, open = 0, 0, 1
            if distance > -Sea.offshore and distance < Sea.inland then
                local left, right = max(0, col - 1), min(n - 1, col + 1)
                local back, front = max(0, row - 1), min(n - 1, row + 1)
                dx = (shores[row * n + right + 1] - shores[row * n + left + 1]) / ((right - left) * step)
                dz = (shores[front * n + col + 1] - shores[back * n + col + 1]) / ((front - back) * step)
                open = exposure(x, z)
            elseif distance <= -Sea.offshore and Terrain.level(x, z) ~= Terrain.sea then
                open = exposure(x, z)
            end
            values[k], values[k + 1] = Terrain.level(x, z), pack(dx, dz, open)
            values[k + 2], values[k + 3], values[k + 4], values[k + 5] = distance, beds[i], 0, 0
            k = k + 6
        end
    end
    g:grid(p.x, p.z, step, n, values)
end

-- The open sea up to the horizon. It lies below the deepest trough and only shows where no patch covers it.
function Sea.horizon(reach)
    local g, values = Geometry.new(), {}
    for i = 0, 3 do
        values[i * 6 + 1], values[i * 6 + 2] = Terrain.sea - 2.6, pack(0, 0, 1)
        values[i * 6 + 3], values[i * 6 + 4], values[i * 6 + 5], values[i * 6 + 6] = -220, Terrain.sea - 9, 0, 0
    end
    g:grid(-reach, -reach, 2 * reach, 2, values)
    g:upload()
    return g
end

return Sea
