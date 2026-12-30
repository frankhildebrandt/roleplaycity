local Materials = require("games.linden.scenery.materials")
local brick, plaster = Materials.brick, Materials.plaster
local walls = {
    brick + 0xb96248, plaster + 0xe9bb83, plaster + 0xe0aa84,
    plaster + 0xe2d4b8, brick + 0xbe806a, plaster + 0xd89a62,
}
local trim = 0xf4debb
local stone = Materials.concrete + trim
local slate, clay = Materials.roof + 0x415767, Materials.roof + 0x9c5040
local dark = 0x31414a
local frameW, frameH, paneW, paneH = 1.6, 2.18, 1.36, 1.93

local function strip(g, x, y, z, mirror, w, h, lower, upper)
    local a, b = x - mirror * w / 2, x + mirror * w / 2
    local lo, hi = y - h / 2, y + h / 2
    g:triangle(a, lo, z, b, lo, z, b, hi, z, lower)
    g:triangle(a, lo, z, b, hi, z, a, hi, z, upper or lower)
end

-- The distant pane and frame share their edges in one plane.
local function flatWindow(g, x, y, z, mirror, blue)
    local side, rail = (frameW - paneW) / 2, (frameH - paneH) / 2
    strip(g, x, y, z, mirror, paneW, paneH, blue)
    for s = -1, 1, 2 do
        strip(g, x + s * (paneW + side) / 2, y, z, mirror, side, paneH, trim)
        strip(g, x, y + s * (paneH + rail) / 2, z, mirror, frameW, rail, trim)
    end
end

local function window(g, x, y, z, mirror, detail, seed)
    local blue = ({0x567385, 0x497083, 0x465b68, 0x617b89})[seed % 4 + 1]
    blue = blue + ((math.floor(x * 13 + y * 17) + seed) % 7 < 3 and Materials.lit or Materials.glass)
    if detail > 1 then return flatWindow(g, x, y, z + mirror * 0.125, mirror, blue) end
    g:box(x, y, z, frameW, frameH, 0.15, trim)
    strip(g, x, y, z + mirror * 0.125, mirror, paneW, paneH, Materials.window(blue))
    g:box(x, y - 1.11, z + mirror * 0.12, 1.91, 0.15, 0.35, stone)
    g:box(x, y + 1.14, z + mirror * 0.13, 1.83, 0.16, 0.29, stone)
    g:box(x, y, z + mirror * 0.16, 0.075, 2, 0.075, trim)
    g:box(x, y + 0.44, z + mirror * 0.16, 1.43, 0.072, 0.075, trim)
    if detail > 0 then return end
    if seed % 3 == 0 then
        g:box(x, y - 0.92, z + mirror * 0.28, 1.59, 0.31, 0.35, 0x8e5142)
        for k = -2, 2 do
            g:oval(x + 0.29 * k, y - 0.72, z + mirror * 0.31, 0.24, 0.19, 0.21, 6, 0x63905d)
            g:oval(x + 0.29 * k, y - 0.59, z + mirror * 0.4, 0.1, 0.1, 0.1, 6, 0xf59471)
        end
    end
end

local function roof(g, x, y, seed, detail)
    local tiles = seed % 3 == 2 and clay or slate
    g:box(x, y, -5.5, 12.84, 0.32, 11.96, stone)
    g:box(x, y + 1.39, -2.52, 12.78, 0.22, 6.72, tiles, 0, 0.412)
    g:box(x, y + 1.39, -8.48, 12.78, 0.22, 6.72, tiles, 0, -0.412)
    for _, sign in ipairs({-1, 1}) do
        local sx = x + 6.36 * sign
        g:triangle(sx, y, -5.5 + 5.85 * sign, sx, y, -5.5 - 5.85 * sign, sx, y + 2.76, -5.5, tiles)
    end
    g:box(x + 4, y + 2.17, -6, 0.95, 3.33, 1.18, brick + 0x9b5846)
    g:box(x + 4, y + 3.87, -6, 1.08, 0.19, 1.32, stone)
    if detail == 2 then return end
    for i = -1, 1 do
        local dx = x + i * 3.3
        g:box(dx, y + 1.17, -1.65, 1.64, 1.8, 1.9, tiles)
        g:box(dx, y + 1.36, -0.65, 1.22, 1.19, 0.09, trim)
        g:box(dx, y + 1.36, -0.59, 1.03, 1.01, 0.08, dark)
        g:box(dx, y + 2.08, -1.9, 1.89, 0.15, 2.94, tiles)
    end
end

return function(g, shop, cell, detail)
    local x, seed = shop.x, cell.seed + shop.index
    local floors = 2 + seed % 3
    local top = 4.3 + floors * 3.15
    local wall = walls[seed % #walls + 1]
    g:box(x, (top + 4.12) / 2, -5.5, 12.76, top - 4.12, 11.27, wall)
    g:box(x, 4.225, -5.5, 12.8, 0.33, 11.93, stone)
    g:box(x, 4.56, -5.5, 12.8, 0.14, 11.6, wall)
    for i = 1, floors do
        local y = 4.25 + (i - 0.5) * 3.15
        for column = -2, 2 do
            window(g, x + column * 2.46, y, 0.18, 1, detail, column + i + seed)
            if detail < 2 then window(g, x + column * 2.46, y, -11.18, -1, detail + 1, column + i) end
        end
        if detail == 0 then
            for _, side in ipairs({-1, 1}) do
                for j = 0, 5 do
                    g:box(x + side * 6.11, y - 1.32 + j * 0.525, 0.19, 0.45, 0.48, 0.18, stone)
                end
            end
        end
    end
    roof(g, x, top, seed, detail)
end
