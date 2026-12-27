local Wood = require("games.linden.scenery.nature.wood")
local Foliage = require("games.linden.scenery.nature.foliage")
local Trees = {fir = require("games.linden.scenery.nature.fir")}
local sin, cos = math.sin, math.cos
local lime = {0x12395232, 0x1255753c, 0x126e9146, 0x128eac56, 0x12a6bd66}
local oak = {0x12334b34, 0x1247673b, 0x125c8046, 0x12749a51, 0x1291ad5d}
local birch = {0x124c623b, 0x12627e43, 0x1289a052, 0x12a4b95d, 0x12bdcb76}

-- Birch grows a high, narrow crown. Oaks spread from a lower, broader fork.
local forms = {
    {species = "lime", colors = lime, radius = 0.27, base = 0.35, limbs = 6, lift = 0.21},
    {species = "oak", colors = oak, radius = 0.284, base = 0.32, limbs = 7, lift = 0.16},
    {species = "birch", colors = birch, radius = 0.216, base = 0.39, limbs = 5, lift = 0.23},
    {species = "lime", colors = lime, radius = 0.255, base = 0.33, limbs = 5, lift = 0.18},
    {species = "oak", colors = oak, radius = 0.28, base = 0.36, limbs = 6, lift = 0.15},
}

local function limb(g, x, y, z, tree, t, bx, by, bz, angle, bark)
    local dx, dz = Wood.axis(tree, t)
    local ax, ay, az = x + dx, y + t * tree.h, z + dz
    local r = tree.w * 0.29
    local mx = ax + (bx - ax) * 0.54 - sin(angle) * r
    local mz = az + (bz - az) * 0.54 + cos(angle) * r
    local my = ay + (by - ay) * (0.43 + 0.12 * sin(angle * 5))
    g:tube(ax, ay, az, mx, my, mz, r, r * 0.71, 6, bark)
    g:tube(mx, my, mz, bx, by, bz, r * 0.76, r * 0.24, 5, bark)
    g:tube(mx, my, mz, bx + sin(angle) * r * 5, by, bz - cos(angle) * r * 5, r * 0.6, 0, 4, bark)
end

function Trees.broadleaf(g, x, y, z, tree, detail)
    local seed, h = tree.variant, tree.h
    local form = forms[seed % #forms + 1]
    local colors = form.colors
    local bark = Wood.trunk(g, x, y, z, tree, detail, form.species)
    local radius = h * (form.radius - seed % 7 * 0.003)
    local base = math.max(2.15 / h, form.base + 0.026 * sin(seed))
    local dx, dz = Wood.axis(tree, detail == 2 and 0.54 or 0.76)
    if detail == 2 then
        local half = h * (1 - base) * 0.5
        Foliage.tuft(g, x + dx, y + h - half, z + dz, radius, half, seed, colors, 3, 0.035)
        return
    end
    for i = 1, form.limbs do
        local t = (i - 1) / form.limbs
        local a = seed + i * 2.4
        local spread = radius * (0.505 + 0.042 * sin(a * 7))
        local reach = base + form.lift + t * 0.19
        local u, v = Wood.axis(tree, reach)
        local bx, bz = x + u + cos(a) * spread, z + v + sin(a) * spread
        local by = y + h * reach
        local w, height = radius * (0.50 - t * 0.05), h * (form.lift - t * 0.04)
        local tone = t < 0.33 and 2 or 3
        if detail == 0 then
            limb(g, x, y, z, tree, math.max(2.07 / h, base - 0.09 + t * 0.21), bx, by, bz, a, bark)
            Foliage.cluster(g, bx, by, bz, w, height, a, colors, tone, 5)
        else
            Foliage.tuft(g, bx, by, bz, w * 1.035, height, a, colors, tone)
        end
    end
    local height = h * (form.species == "birch" and 0.23 or 0.195)
    if detail == 0 then
        Foliage.cluster(g, x + dx, y + h - height, z + dz, radius * 0.74, height, seed, colors, 4, 6)
    else
        Foliage.tuft(g, x + dx, y + h - height, z + dz, radius * 0.84, height, seed, colors, 4)
    end
end

return Trees
