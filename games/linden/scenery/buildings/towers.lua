local Materials = require("games.linden.scenery.materials")
local Towers = {}
local red, white = Materials.plaster + 0xb34232, Materials.plaster + 0xf2e5ce
local oak, stone = Materials.planks + 0x684634, Materials.exterior(Materials.concrete + 0x82766c)
local sides = {24, 16, 10, 6}

local function drum(k, y, top, r, tip, color)
    k:tube(0, y, 0, 0, top, 0, r, tip, sides[k.detail + 1], color)
end

local function railing(k, y, radius, count)
    for i = 1, count do
        local a, b = 2 * math.pi * (i - 1) / count, 2 * math.pi * i / count
        local x, z = radius * math.sin(a), radius * math.cos(a)
        k:box(x, y + 0.53, z, 0.11, 1.12, 0.11, k.iron)
        k:tube(x, y + 1.06, z, radius * math.sin(b), y + 1.06, radius * math.cos(b), 0.073, 0.073, 5, k.iron)
    end
end

function Towers.lighthouse(k, b)
    local h, r = b.h, math.min(b.w, b.d) / 2
    drum(k, -1.5, h * 0.12, r * 0.965, r * 0.88, stone)
    drum(k, h * 0.12, h * 0.33, r * 0.88, r * 0.77, white)
    drum(k, h * 0.33, h * 0.51, r * 0.77, r * 0.68, red)
    drum(k, h * 0.51, h * 0.69, r * 0.68, r * 0.59, white)
    drum(k, h * 0.69, h * 0.8, r * 0.59, r * 0.54, red)
    drum(k, h * 0.8, h * 0.84, r * 0.54, r * 0.82, k.iron)
    drum(k, h * 0.84, h * 0.94, r * 0.46, r * 0.46, 0x18ffda86)
    drum(k, h * 0.94, h, r * 0.58, 0, red)
    if k.detail >= 3 then return end
    drum(k, h * 0.84, h * 0.86, r * 0.58, r * 0.55, k.iron)
    drum(k, h * 0.93, h * 0.94, r * 0.58, r * 0.58, k.iron)
    if k.detail == 2 then return end
    for i = 1, 8 do
        local angle = math.pi * i / 4
        k:box(r * 0.46 * math.cos(angle), h * 0.895, r * 0.46 * math.sin(angle), 0.16, h * 0.08, 0.16, k.iron)
    end
    for s = -1, 1, 2 do
        for i = 1, 4 do
            k:box(0, h * (0.08 + i * 0.16), s * r * (0.902 - 0.08 * i), 0.77, 1.67, 0.23, k.iron)
        end
    end
    k:box(0, 1.56, r * 0.838, 2.33, 3.59, r * 0.215, stone)
    k:door(0, r * 0.948, 1.8, 2.99, red)
    if k.detail == 0 then railing(k, h * 0.84, r * 0.78, 16) end
end

local function sails(k, b)
    local radius = math.min(b.w * 0.54, b.h * 0.32)
    local y, z = b.h * 0.72, b.d * 0.452
    k:tube(0, y, 0, 0, y, z + 0.42, 0.47, 0.47, 8, oak)
    for i = 1, 4 do
        local a = i * math.pi / 2 + 0.69
        local dx, dy = math.cos(a), math.sin(a)
        k:box(dx * radius / 2, y + dy * radius / 2, z, radius, 0.29, 0.3, oak, a)
        k:box(dx * radius * 0.64 - dy * 0.7, y + dy * radius * 0.64 + dx * 0.7, z,
              radius * 0.72, 1.28, 0.1, white, a)
        if k.detail <= 1 then
            k:box(dx * radius * 0.64 - dy * 1.35, y + dy * radius * 0.64 + dx * 1.35, z,
                  radius * 0.72, 0.11, 0.17, oak, a)
        end
        if k.detail == 0 then
            for j = 0, 5 do
                local t = radius * (0.28 + j * 0.14)
                k:box(dx * t - dy * 0.7, y + dy * t + dx * 0.7, z, 0.08, 1.36, 0.15, oak, a)
            end
        end
    end
end

function Towers.mill(k, b)
    local h, r = b.h, math.min(b.w, b.d) / 2
    drum(k, -1.5, h * 0.26, r * 0.8, r * 0.76, Materials.exterior(Materials.brick + 0xa4553e))
    drum(k, h * 0.26, h * 0.72, r * 0.74, r * 0.47, Materials.exterior(Materials.plaster + 0xe7d2ab))
    drum(k, h * 0.72, h * 0.84, r * 0.56, r * 0.42, k.slate)
    drum(k, h * 0.84, h, r * 0.42, 0, k.slate)
    sails(k, b)
    if k.detail == 3 then return end
    drum(k, h * 0.24, h * 0.26, r * 0.98, r * 0.98, oak)
    if k.detail == 2 then return end
    k:door(0, r * 0.8, 2.67, 3.74, Materials.planks + 0x355e52)
    for s = -1, 1, 2 do
        for i = 1, 2 do
            local x = s * r * (0.74 - 0.085 * i)
            k:box(x, h * (0.26 + 0.145 * i), 0, 0.31, 1.66, 1.1, k.iron)
            k:box(0, h * (0.26 + 0.145 * i), x, 1.1, 1.66, 0.31, k.iron)
        end
    end
    if k.detail == 0 then railing(k, h * 0.26, r * 0.945, 16) end
end

return Towers
