local M = require("games.linden.scenery.materials")
local Railing = {height = 1.06}
local iron, brass = M.iron + 0x36454a, M.iron + 0xc28539
local rust = M.iron + 0x6d4a35
local bay, rails = 1.9, {0.24, 0.52, 0.8}

local function post(k, x, stout)
    local sides = k.detail == 0 and 8 or 4
    local r = stout and 0.062 or 0.04
    k:post(x, 0, 0, r + 0.035, 0.05, iron, r + 0.03, sides)
    k:post(x, 0.05, 0, r, Railing.height - 0.03, iron, r * 0.86, sides)
    if k.detail > 0 then return end
    k:post(x, 0.05, 0, r + 0.014, 0.09, rust, r + 0.004, 8)
    if stout then
        k:post(x, 0.94, 0, 0.076, 0.03, brass, 0.076, 8)
        k:ball(x, 1.13, 0, 0.078, iron)
    end
end

-- Cast posts carry a round handrail and three thin bars. A stout post closes either end.
function Railing.draw(k, length)
    if k.detail == 3 then return end
    local half, n = length / 2, math.max(1, math.floor(length / bay + 0.5))
    for i = 0, n do post(k, i * length / n - half, i == 0 or i == n) end
    local sides = k.detail == 0 and 8 or 4
    k:rod(-half, Railing.height, 0, half, Railing.height, 0, 0.034, iron, sides)
    for _, y in ipairs(rails) do k:rod(-half, y, 0, half, y, 0, 0.014, iron, k.detail == 0 and 5 or 3) end
end

-- Stand a railing between two points on the coping.
function Railing.install(site, x, z, u, v, y)
    local dx, dz = u - x, v - z
    local length = math.sqrt(dx * dx + dz * dz)
    local degrees = math.deg(math.atan2(-dz, dx))
    site.part(Railing.draw, (x + u) / 2, (z + v) / 2, degrees, length).y = y
    site.solid((x + u) / 2, (z + v) / 2, length, 0.1, Railing.height, y, degrees)
end

return Railing
