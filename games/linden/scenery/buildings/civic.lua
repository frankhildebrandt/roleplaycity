local Materials = require("games.linden.scenery.materials")
local Civic = {}
local copper, brick, gold = 0x41786e, Materials.exterior(Materials.brick + 0xaa5e48), 0xe4b86a

local function arch(k, x, y, z, radius)
    k:box(x, y / 2, z, radius * 2, y, 0.36, k.trim)
    k:tube(x, y, z, x, y, z + 0.18, radius, radius, 16, k.trim)
    local inner = radius - 0.26
    k:panel(x, y / 2, z + 0.2, inner * 2, y, k.glass)
    k:tube(x, y, z + 0.19, x, y, z + 0.21, inner, inner, 16, k.glass)
    if k.detail > 0 then return end
    k:box(x, y, z + 0.24, inner * 2, 0.16, 0.13, k.iron)
    k:box(x, y / 2 + inner / 2, z + 0.24, 0.11, y + inner, 0.13, k.iron)
    for s = -1, 1, 2 do
        k:box(x + inner * 0.35 * s, y + inner * 0.35, z + 0.24, 0.085, inner, 0.13, k.iron, -s * math.pi / 4)
    end
end

-- The rim meets the circular pane at its edge, with no solid disk behind the glass.
local function roseWindow(k, y, z)
    local back, rim, glass = z + 0.27, z + 0.35, z + 0.39
    local inner, outer = 1.84, 2.08
    local ix, iy, ox, oy = inner, y, outer, y
    for i = 1, 16 do
        local a = i * math.pi / 8
        local c, s = math.cos(a), math.sin(a)
        local u, v = inner * c, y + inner * s
        local x, h = outer * c, y + outer * s
        k:tri(0, y, glass, ix, iy, glass, u, v, glass, k.glass)
        k:tri(ix, iy, glass, ox, oy, rim, x, h, rim, k.trim)
        k:tri(ix, iy, glass, x, h, rim, u, v, glass, k.trim)
        k:tri(ox, oy, back, x, h, back, x, h, rim, k.trim)
        k:tri(ox, oy, back, x, h, rim, ox, oy, rim, k.trim)
        ix, iy, ox, oy = u, v, x, h
    end
end

function Civic.hall(k, b)
    local w, h, d = b.w * 0.97, b.h, b.d * 0.9
    local eave, ridge = h * 0.46, h * 0.742
    k:body(w, d, eave, brick)
    k:gable(0, 0, b.w, d + 0.44, eave, h * 0.69, brick, copper)
    k:box(0, (eave + ridge) / 2, 0, w * 0.59, ridge - eave, d + 0.54, brick)
    k:gable(0, 0, w * 0.63, d + 0.67, ridge, h, brick, copper)
    if k.detail == 3 then return end
    local z = d / 2
    k:box(0, eave - 0.68, 0, w + 0.36, 0.33, d + 0.66, k.trim)
    for i = -2, 2 do
        local x = i * w * 0.194
        if k.detail == 2 then
            k:panel(x, 2.4, z + 0.12, w * 0.115, 4.6, k.glass)
        else
            arch(k, x, h * 0.2, z, w * 0.07)
            k:window(x, h * 0.225, -z, w * 0.117, h * 0.242, k.glass)
        end
    end
    local y = h * 0.594
    roseWindow(k, y, z)
    if k.detail == 2 then return end
    for s = -1, 1, 2 do
        for i = -2, 2 do
            k:panel(s * (w / 2 + 0.06), h * 0.23, i * d * 0.18, d * 0.11, h * 0.27, k.glass, true)
            k:panel(s * (w * 0.295 + 0.06), h * 0.65, i * d * 0.18, d * 0.125, h * 0.1, k.glass, true)
        end
        k:window(s * w * 0.19, h * 0.6, z + 0.27, 1.53, 2.44, k.glass)
        k:window(s * w * 0.19, h * 0.6, -z - 0.27, 1.53, 2.44, k.glass)
        k:box(w * 0.48 * s, eave / 2, z, 0.4, eave, 0.72, k.trim)
    end
    for i = 0, 5 do k:box(0, y, z + 0.43, 0.12, 3.78, 0.11, k.iron, math.pi * i / 6) end
    k:tube(0, y, z + 0.4, 0, y, z + 0.56, 0.36, 0.36, 12, gold)
end

function Civic.dial(b)
    return b.h * 0.566, b.d * 0.43, b.w * 0.251
end

local function dial(k, b, s)
    local y, offset, r = Civic.dial(b)
    local z = s * offset
    local n = k.detail == 0 and 32 or 16
    k:tube(0, y, z, 0, y, z + s * 0.25, r, r, n, k.iron)
    k:tube(0, y, z, 0, y, z + s * 0.32, r * 0.88, r * 0.88, n, k.trim)
    if k.detail == 2 then return end
    for i = 1, 12 do
        local a = i * math.pi / 6
        k:box(r * 0.76 * math.cos(a), y + r * 0.76 * math.sin(a), z + s * 0.37, 0.37, 0.12, 0.1, k.iron, a)
    end
    k:tube(0, y, z + s * 0.39, 0, y, z + s * 0.59, 0.27, 0.27, 10, gold)
end

function Civic.clock(k, b)
    local w, h, d = b.w, b.h, b.d
    k:body(w * 0.86, d * 0.86, h * 0.69, brick)
    k:box(0, h * 0.69, 0, w, h * 0.03, d, k.trim)
    k:box(0, h * 0.747, 0, w * 0.67, h * 0.095, d * 0.67, k.iron)
    k:spire(w * 0.86, d * 0.86, h * 0.79, h, copper)
    if k.detail == 3 then return end
    k:box(0, h * 0.443, 0, w * 0.91, 0.52, d * 0.91, k.trim)
    for s = -1, 1, 2 do
        dial(k, b, s)
        if k.detail < 2 then
            for i = -1, 1 do
                k:box(i * w * 0.29, h * 0.742, s * d * 0.334, 0.71, h * 0.094, 0.65, k.trim)
            end
            for t = -1, 1, 2 do
                k:box(w * 0.409 * s, h * 0.34, d * 0.409 * t, 0.95, h * 0.68, 0.95, k.trim)
                k:panel(w * 0.435 * s, h * 0.559, d * 0.12 * t, 1.3, h * 0.146, k.iron, true)
            end
            for i = 2, 4 do k:window(0, h * i * 0.091, s * d * 0.43, 1.44, 2, k.glass) end
        end
    end
    if k.detail <= 1 then arch(k, 0, h * 0.09, d * 0.43, 2.15) end
end

return Civic
