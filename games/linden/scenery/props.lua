local Materials = require("games.linden.scenery.materials")
local Seats = require("games.linden.seats")
local Props = {}
local iron, wood = 0x304346, 0xb5754a
local greens = Materials.palette(Materials.leaves, {0x709951, 0x589065, 0x87a951, 0x9eba57, 0x4e8060})

function Props.tree(g, x, z, seed, detail)
    g:box(x, 0.21, z, 1.9, 0.42, 1.9, Materials.concrete + 0xb5ab9a)
    g:box(x, 0.44, z, 1.65, 0.05, 1.65, Materials.soil + 0x746147)
    local height = 4.55 + seed % 4 * 0.21
    g:plant(x, 0.46, z, height + 2.2, 1)
    g:tube(x, 0.34, z, x + 0.14, 3.6, z, 0.21, 0.12, 8, Materials.bark + 0x745741)
    if detail > 0 then
        g:oval(x, height, z, 2.45, 2.2, 2.4, 8, Materials.leaves + 0x709a56)
        g:still()
        return
    end
    for i = 1, 7 do
        local angle = i * 2.4 + seed
        local dx, dz = math.sin(angle), math.cos(angle)
        local y = height - 1 + i * 0.3
        g:tube(x + 0.14, 2.1 + i * 0.12, z, x + dx * 1.2, y, z + dz * 1.2, 0.1, 0.05, 6, Materials.bark + 0x795b43)
        g:oval(x + dx * 1.1, y, z + dz * 1.15, 1.28, 1.2, 1.35, 8, greens[(i + seed) % 5 + 1])
    end
    g:oval(x, height + 1.3, z, 1.5, 1.35, 1.46, 9, Materials.leaves + 0x94b95d)
    for i = 0, 7 do
        local a = i * math.pi / 4
        g:oval(x + math.cos(a) * 0.64, 0.55, z + math.sin(a) * 0.64, 0.36, 0.27, 0.36, 6, Materials.leaves + 0x7d9845)
    end
    g:still()
end

function Props.plant(g, x, y, z, scale)
    local size = 0.36 * scale
    g:tube(x, y, z, x, y + size * 1.45, z, size * 0.72, size, 10, 0xb56548)
    g:tube(x, y + size * 1.28, z, x, y + size * 1.5, z, size * 1.08, size * 1.08, 10, 0xd9895c)
    for i = 1, 5 do
        local dx, dz = math.cos(i * 2.51) * size * 0.55, math.sin(i * 2.51) * size * 0.55
        g:oval(x + dx, y + size * 2.05, z + dz, size * 0.6, size, size * 0.55, 6,
               i % 2 == 0 and 0x417c55 or 0x6a9659)
    end
    g:oval(x, y + size * 2.7, z, size * 0.61, size * 1.15, size * 0.64, 7, 0x84a953)
end

function Props.bench(g, x, z)
    for i = -2, 2 do
        g:box(x, 0.46, z + 0.145 * i, 2.56, 0.065, 0.121, wood)
    end
    for i = 1, 3 do
        g:box(x, 0.47 + i * 0.16, z + 0.34, 2.56, 0.125, 0.06, wood)
    end
    for _, side in ipairs({-1, 1}) do
        g:box(x + side, 0.24, z - 0.25, 0.085, 0.48, 0.08, iron)
        g:box(x + side, 0.51, z + 0.32, 0.085, 1.02, 0.08, iron)
        g:box(x + side, 0.4, z, 0.09, 0.09, 0.7, iron)
    end
end

function Props.lamp(g, x, z)
    g:tube(x, 0, z, x, 0.51, z, 0.18, 0.12, 10, iron)
    g:tube(x, 0.51, z, x, 3.8, z, 0.082, 0.052, 8, iron)
    g:tube(x, 3.78, z, x, 4.02, z, 0.09, 0.3, 8, iron)
    g:tube(x, 4.02, z, x, 4.58, z, 0.21, 0.35, 8, 0x18ffe3a2)
    g:tube(x, 4.58, z, x, 4.86, z, 0.43, 0.06, 8, iron)
    g:oval(x, 4.9, z, 0.075, 0.1, 0.075, 6, iron)
end

function Props.table(g, x, z, accent)
    g:tube(x, 0.02, z, x, 0.08, z, 0.33, 0.28, 10, iron)
    g:tube(x, 0.08, z, x, 0.78, z, 0.065, 0.065, 8, iron)
    g:tube(x, 0.78, z, x, 0.854, z, 0.54, 0.54, 16, 0xd8a876)
    g:tube(x, 0.854, z, x, 1.035, z, 0.07, 0.052, 8, 0xeee7d7)
    g:oval(x, 1.06, z, 0.09, 0.065, 0.09, 6, 0xe5895e)
    for _, side in ipairs({-1, 1}) do
        local px = x + side * Seats.chairOffset
        g:box(px, 0.47, z, 0.54, 0.08, 0.54, accent)
        for _, dz in ipairs({-0.21, 0.21}) do
            g:box(px - side * 0.2, 0.24, z + dz, 0.052, 0.46, 0.052, iron)
            g:box(px + side * 0.2, 0.48, z + dz, 0.052, 0.96, 0.052, iron)
        end
        g:box(px + side * 0.2, 0.86, z, 0.07, 0.25, 0.56, accent)
        g:tube(x + 0.28 * side, 0.86, z - 0.1, x + 0.28 * side, 0.975, z - 0.1, 0.055, 0.075, 8, 0xf8f2d9)
        g:tube(x + 0.28 * side, 0.974, z - 0.1, x + 0.28 * side, 0.979, z - 0.1, 0.057, 0.057, 8, 0x673f30)
    end
end

return Props
