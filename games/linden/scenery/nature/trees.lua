local Trees = {}
local firs = {
    {0x27483d, 0x34604c, 0x46745a},
    {0x324d3b, 0x43684b, 0x618354},
    {0x294843, 0x3c6159, 0x527b6b},
}
local leaves = {
    {0x506d3d, 0x729344, 0x93af56},
    {0x496a40, 0x65894b, 0x82a454},
    {0x406047, 0x598055, 0x74a365},
    {0x656e37, 0x959b44, 0xb6b854},
}

local function trunk(g, x, y, z, tree, detail, bark)
    local r = tree.w * 0.53
    local top = y + tree.h * 0.63
    g:tube(x, y - tree.w, z, x, top, z, r, detail == 2 and 0 or r * 0.48, detail == 0 and 7 or 3, bark)
    if detail > 0 then return end
    for i = 1, 3 do
        local a = tree.variant + i * 2.094
        g:tube(x + r * math.cos(a), y - r, z + r * math.sin(a), x, y + tree.w * 1.8, z,
               r * 0.68, 0, 3, bark)
    end
end

-- Each level keeps the lower branches and the leader at the same height across LODs.
function Trees.fir(g, x, y, z, tree, detail)
    local h, seed = tree.h, tree.variant
    local palette = firs[seed % #firs + 1]
    local skirt = 0.16 + seed % 13 * 0.008
    local radius = h * (0.13 + seed % 11 * 0.004)
    trunk(g, x, y, z, tree, detail, 0x645040)
    local levels = detail == 2 and 2 or 5
    local sides = detail == 0 and 8 or detail == 1 and 5 or 3
    for i = 1, levels do
        local t = (i - 1) / levels
        local base = y + h * (skirt + (1 - skirt) * t)
        local top = math.min(y + h, base + h * (1 - skirt) * 1.62 / levels)
        local r = radius * (1 - t * 0.72)
        local color = palette[1 + math.floor(t * 3)] + 0x12000000
        local core = detail == 0 and 0.75 or 1
        g:tube(x, base, z, x, top, z, r * core, 0, sides, color)
        if detail == 0 and i < levels then
            for j = 1, 7 do
                local a = seed + i * 0.85 + j * 0.898
                local length = r * (0.82 + 0.13 * math.sin(a * 31))
                local dx, dz = length * math.cos(a), length * math.sin(a)
                local by = base + r * (0.17 * math.cos(a * 17) - 0.08)
                g:tube(x + dx, by, z + dz, x + dx * 0.16, top - r * 0.39, z + dz * 0.16,
                       r * 0.28, 0, 5, color)
            end
        end
    end
end

function Trees.broadleaf(g, x, y, z, tree, detail)
    local h, seed = tree.h, tree.variant
    local palette = leaves[seed % #leaves + 1]
    local bark = seed % 7 == 0 and 0xb5ab96 or 0x715845
    local r = h * (0.25 + seed % 10 * 0.006)
    trunk(g, x, y, z, tree, detail, bark)
    if detail == 2 then
        g:oval(x, y + h * 0.67, z, r, h * 0.33, r, 6, palette[2])
        return
    end
    for i = 1, detail == 0 and 4 or 3 do
        local a = seed + i * 2.4
        local bx, bz = x + math.cos(a) * r * 0.48, z + math.sin(a) * r * 0.48
        local by = y + h * (0.51 + 0.05 * i)
        if detail == 0 then
            g:tube(x, y + h * (0.23 + 0.04 * i), z, bx, by, bz, tree.w * 0.28, tree.w * 0.12, 4, bark)
        end
        local leaves = palette[i % 2 + 1] + 0x12000000
        g:oval(bx, by, bz, r * 0.63, h * 0.203, r * 0.65, detail == 0 and 8 or 6, leaves)
        if detail == 0 then
            for k = 1, 3 do
                local b = a + k * 2.2
                g:oval(bx + r * 0.42 * math.cos(b), by + r * math.sin(b * 3) * 0.35,
                       bz + r * 0.45 * math.sin(b), r * 0.4, r * 0.51, r * 0.45, 6, leaves)
            end
        end
    end
    g:oval(x, y + h * 0.785, z, r * 0.77, h * 0.215, r * 0.72, detail == 0 and 8 or 6, palette[3] + 0x12000000)
end

return Trees
