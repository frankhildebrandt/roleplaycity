local Wares = {}
local fruits = {0xba4033, 0x94b246, 0xea9138, 0x874765}
local blossoms = {0xf6bf51, 0xe8776b, 0xffe6bc, 0xb079a6}
local pine, shadow = 0xc28b54, 0x885237

local function crate(g, x, z, detail)
    g:box(x, 1.01, z, 0.88, 0.18, 0.71, shadow)
    if detail > 0 then return end
    for s = -1, 1, 2 do
        g:box(x + s * 0.419, 1.086, z, 0.05, 0.17, 0.71, pine)
        g:box(x, 1.065, z + s * 0.332, 0.88, 0.14, 0.055, pine)
    end
    g:box(x, 1.038, z + 0.379, 0.24, 0.145, 0.04, 0x334643)
    g:box(x, 1.048, z + 0.405, 0.13, 0.021, 0.02, 0xf3daa7)
end

function Wares.fruit(g, x, z, detail, i)
    crate(g, x, z, detail)
    local color = fruits[i]
    if detail > 0 then
        g:oval(x, 1.17, z, 0.42, 0.19, 0.34, 6, color)
        return
    end
    for j = -1, 1 do
        for row = -1, 1 do
            local y = 1.2 - row * 0.039
            g:oval(x + 0.249 * j, y, z + row * 0.211, 0.123, 0.113, 0.118, 6, color)
        end
    end
    for s = -1, 1, 2 do
        g:oval(x + s * 0.127, 1.35, z - 0.079, 0.124, 0.115, 0.119, 6, color)
        g:oval(x + s * 0.15, 1.46, z - 0.079, 0.065, 0.025, 0.042, 5, 0x4d723c)
    end
end

function Wares.flowers(g, x, z, detail, i)
    local y = 1.61 + i % 2 * 0.13
    g:tube(x, 0.94, z, x, 1.33, z, 0.17, 0.25, 8, i % 2 == 0 and 0x8c9b9d or 0xab5f48)
    g:oval(x, y - 0.18, z, 0.33, 0.29, 0.31, 6, 0x50724c)
    if detail > 0 then
        g:oval(x, y, z, 0.32, 0.24, 0.32, 6, blossoms[i])
        return
    end
    g:tube(x, 1.29, z, x, 1.34, z, 0.264, 0.264, 8, 0xd3c6a9)
    for j = 0, 6 do
        local a = i + j * 2.4
        local u, v = x + 0.25 * math.cos(a), z + 0.24 * math.sin(a)
        local top = y + j % 3 * 0.096
        g:tube(x, 1.31, z, u, top, v, 0.024, 0.018, 4, 0x41653f)
        g:oval(u, top, v, 0.114, 0.108, 0.12, 6, blossoms[i])
        g:oval(u, top + 0.05, v + 0.09, 0.046, 0.041, 0.043, 4, 0xe5a344)
    end
end

function Wares.bread(g, x, z, detail, i)
    crate(g, x, z, detail)
    local crust = i % 2 == 1 and 0xda9141 or 0xac632c
    for j = -1, 1 do
        local u = x + j * 0.26
        g:oval(u, 1.19, z, 0.136, 0.142, 0.319, detail == 0 and 8 or 5, crust)
        if detail == 0 then
            for m = -1, 1 do g:box(u, 1.315 - 0.02 * math.abs(m), z + 0.132 * m, 0.13, 0.022, 0.046, 0xf3cb84, 0.25) end
        end
    end
end

return Wares
