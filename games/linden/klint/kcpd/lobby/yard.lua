local F = require("games.linden.klint.kcpd.lobby.fittings")
local M = require("games.linden.scenery.materials")
local iron, concrete, yellow = M.iron + 0x263435, M.concrete + 0x908e82, M.chalk + 0xd9a544
local lamp = 0x18ffe3b9
local ground = -0.12

-- The continuous collision strip also covers the gaps between the pickets.
local function fence(b, x, z, width, depth)
    local n = math.ceil((width + depth) / 0.18)
    local w, d = math.max(0.13, width), math.max(0.13, depth)
    b:solid(x, 1.48, z, w, 3.2, d)
    b:box(x, 0.08, z, w, 0.4, d, concrete)
    for _, y in ipairs({0.36, 1.55, 2.85}) do b:box(x, y, z, w, 0.068, d, iron) end
    for j = 0, n do
        local t = j / n - 0.5
        local size = (j % 14 == 0 or j == n) and 0.116 or 0.035
        b:box(x + t * width, 1.67, z + t * depth, size, 2.8, size, iron)
    end
end

local function entrance(b)
    fence(b, 20.1, 2, 4.2, 0)
    fence(b, 31.9, 2, 4.2, 0)
    fence(b, 34, 21, 0, 38)
    fence(b, 26, 40, 16, 0)
    b:door(26, 2, 7.6, 0, "gate")
    for _, x in ipairs({21.94, 30.06}) do
        b:wall(x, 1.61, 2, 0.48, 3.46, 0.52, concrete)
        b:box(x, 3.36, 2, 0.56, 0.1, 0.57, iron)
        b:box(x, 3.04, 1.72, 0.31, 0.28, 0.085, lamp)
        b:box(x, 1.01, 1.68, 0.26, 0.52, 0.16, iron)
        b:box(x, 1.14, 1.593, 0.18, 0.04, 0.02, 0x0199cfbf)
        b:box(x, 0.95, 1.593, 0.11, 0.12, 0.02, 0x738281)
    end
    b:box(26, 3.6, 2, 8.62, 0.57, 0.42, F.navy)
    b:box(26, 3.38, 1.78, 8.62, 0.037, 0.042, F.brass)
    b:sign("CUSTODY  /  AUTHORIZED VEHICLES", 26, 3.64, 1.777, 0.248, 180, 0xffebc3)
    b:lamp(26, 3.22, 1.62, 6, 0xffe6c6, 0.8)
end

local function transfer(b)
    b:box(22.9, 3.99, 30, 9.8, 0.31, 11, F.navy)
    b:box(22.9, 4.14, 30, 9.84, 0.044, 11.04, F.brass)
    for _, z in ipairs({24.86, 35.14}) do
        b:wall(27.27, 1.86, z, 0.29, 4.04, 0.29, iron)
        b:wall(27.27, 0.37, z, 0.55, 0.98, 0.55, concrete)
        b:box(27.27, 1.11, z, 0.301, 0.27, 0.301, yellow)
        b:box(22.9, 3.72, z, 9.8, 0.23, 0.29, iron)
    end
    for _, z in ipairs({27.2, 32.8}) do
        b:box(22.9, 3.8, z, 5, 0.09, 0.29, lamp)
        b:lamp(22.9, 3.52, z, 7, 0xffedd7, 1.18)
        b:post(20.7, ground, z, 0.21, 1.13, iron, nil, 12)
        b:post(20.7, 0.69, z, 0.216, 0.14, yellow, nil, 12)
        b:solid(20.7, 0.45, z, 0.21, 1.13, 0.21)
    end
    b:box(18.14, 3.64, 30, 0.22, 0.61, 3.34, F.navy)
    b:sign("INTAKE", 18.26, 3.64, 30, 0.242, 90, 0xffebc3)
end

return function(b)
    b:box(26, ground - 0.075, 20, 16, 0.15, 40, M.asphalt + 0x424547)
    for _, x in ipairs({22, 26.5}) do b:box(x, ground + 0.004, 30, 0.095, 0.008, 9, yellow) end
    b:box(24.25, ground + 0.004, 34.54, 4.6, 0.008, 0.099, yellow)
    for j = 0, 5 do b:box(20.5, ground + 0.004, 27.5 + j, 2.3, 0.008, 0.12, yellow, 24) end
    entrance(b)
    transfer(b)
end
