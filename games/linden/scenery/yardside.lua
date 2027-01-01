local Kit = require("games.linden.scenery.buildings.kit")
local Materials = require("games.linden.scenery.materials")
local place = require("games.linden.island.quay_rubbish")
local column, face, top = 2.46, 5.64, 4.08
local stone, steel = Materials.concrete + 0x8f8778, Materials.iron + 0x4d5a5c
local washes = Materials.palette(Materials.plaster, {0xd9c3a0, 0xc9b290, 0xd3cdbb})
local doors = {0x2f5148, 0x7a3b2c, 0x3b4f63}
local lamp, zinc = 0x18ffdca4, Materials.iron + 0x8a9492
local bins, crate = {0x2f3b3d, 0x2f4f6b, 0x54683c}, Materials.planks + 0xa9783f

local function window(k, x, y, w, h, bars)
    k:window(x, y, face, w, h, k.glass)
    if not bars or k.detail > 0 then return end
    for i = -3, 3 do k:box(x + i * w / 7, y, face + 0.13, 0.024, h + 0.06, 0.024, steel) end
    for s = -1, 1, 2 do k:box(x, y + s * h * 0.36, face + 0.13, w + 0.1, 0.03, 0.03, steel) end
end

local function light(k, x, y)
    k:box(x, y, face + 0.1, 0.15, 0.24, 0.2, lamp)
    k:box(x, y + 0.15, face + 0.13, 0.25, 0.05, 0.28, steel)
end

-- Goods come in through two wide leaves under a tin roof. Rubber on the step takes the knocks of the trolleys.
local function delivery(k, x, paint)
    for s = -1, 1, 2 do k:door(x + s * 0.52, face, 1.0, 2.32, Materials.planks + paint) end
    k:box(x, 2.78, face + 0.52, 2.7, 0.07, 1.1, zinc, 0, 0.16)
    if k.detail > 1 then return end
    k:box(x, 0.05, face + 0.24, 2.5, 0.16, 0.48, stone)
    light(k, x + 1.52, 2.2)
    if k.detail > 0 then return end
    for s = -1, 1, 2 do
        k:box(x + s * 1.12, 0.05, face + 0.5, 0.22, 0.13, 0.05, 0x1d2426)
        k:box(x + s * 1.2, 2.6, face + 0.34, 0.05, 0.05, 0.7, steel, 0, 0.55)
    end
end

-- The tenants above the shop leave by their own door and carry the rubbish just a few steps.
local function stairs(k, x, paint)
    k:door(x, face, 1.06, 2.24, Materials.planks + paint)
    if k.detail > 1 then return end
    k:box(x, 0.04, face + 0.2, 1.5, 0.14, 0.4, stone)
    light(k, x, 2.66)
end

local function rubbish(k, x, seed)
    if k.detail > 1 then return end
    for i = 0, 1 do
        local u, color = x + i * 0.74, bins[(seed + i) % #bins + 1]
        k:box(u, 0.54, face + 0.48, 0.58, 1.02, 0.68, color)
        k:box(u, 1.09, face + 0.49, 0.64, 0.08, 0.78, color, 0, 0.06)
    end
    if k.detail > 0 then return end
    for i = 0, seed % 3 do k:box(x - 0.86, 0.17 + i * 0.3, face + 0.4, 0.58, 0.27, 0.42, crate) end
end

local function pipes(k, x)
    if k.detail > 1 then return end
    k:tube(x, 0.16, face + 0.1, x, 4.1, face + 0.1, 0.055, 0.055, 8, zinc)
    k:tube(x, 0.16, face + 0.1, x, 0.07, face + 0.25, 0.055, 0.055, 8, zinc)
    if k.detail > 0 then return end
    for i = 0, 2 do k:box(x, 0.7 + i * 1.3, face + 0.06, 0.18, 0.05, 0.14, steel) end
end

-- The rear of a quay house at street level, seen from the old market. All openings stand below the windows upstairs.
return function(g, shop, seed, detail)
    local k = Kit.new(g, {x = shop.x, y = 0, z = -5.5, facing = -1, seed = seed, kind = "house"}, detail)
    local s, paint = seed % 2 == 0 and 1 or -1, doors[seed % #doors + 1]
    k:box(0, top / 2, face - 0.06, 12.76, top, 0.13, washes[seed % #washes + 1])
    k:box(0, 0.2, face + 0.03, 12.72, 0.56, 0.08, stone)
    window(k, -2 * s * column, 2.1, 1.5, 1.15, true)
    delivery(k, -s * column * 0.9, paint)
    window(k, s * column * 0.35, 2.45, 1.1, 0.7, true)
    window(k, s * column * 1.15, 2.05, 1.35, 1.35)
    stairs(k, 2 * s * column, paint)
    rubbish(k, 0.045 - place(seed), seed)
    pipes(k, 6.3)
end
