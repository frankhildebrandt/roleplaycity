local Materials = require("games.linden.scenery.materials")
local Wood = require("games.linden.scenery.nature.wood")
local Fallen = {}
local sin, cos = math.sin, math.cos
local bark, inside = {Materials.bark + 0x5d4a3a, Materials.bark + 0x4e4337, Materials.bark + 0x6b5442}, Materials.planks + 0xb08a5c
local moss = Materials.grass + 0x465a2c

-- Standing trees keep some distance to the whole length of the trunk.
local function free(plants, x, z, dx, dz, half)
    for _, tree in ipairs(plants) do
        local u, v = tree.x - x, tree.z - z
        local t = math.max(-half, math.min(half, u * dx + v * dz))
        if (u - t * dx)^2 + (v - t * dz)^2 < (0.7 + tree.w / 2)^2 then return false end
    end
    return true
end

-- Every third tile of the forest has a trunk lying on the ground. It stays inside its own tile like all other solids.
function Fallen.populate(cell, plants, random)
    local chance, yaw, seed = random(), random() * math.pi, math.floor(random() * 1000)
    local half, w = 2.2 + 1.6 * random(), 0.34 + 0.2 * random()
    local x, z = cell.x + (random() - 0.5) * (46 - 2 * half), cell.z + (random() - 0.5) * (46 - 2 * half)
    local terrain, dx, dz = plants.terrain, cos(yaw), -sin(yaw)
    if chance > 0.36 or not free(plants, x, z, dx, dz, half) then return end
    for _, t in ipairs({-half, 0, half}) do
        local _, biome = terrain.sample(x + t * dx, z + t * dz)
        if biome ~= "forest" or not plants.clear(x + t * dx, z + t * dz, 1.6) then return end
    end
    local a, b = terrain.height(x - half * dx, z - half * dz), terrain.height(x + half * dx, z + half * dz)
    if math.abs(a - b) > 1.2 then return end
    local log = {
        kind = "log", variant = seed, x = x, y = math.min(a, b), z = z, w = 2 * half, d = w, h = math.abs(a - b) + w,
        cos = cos(yaw), sin = sin(yaw), from = a, to = b, vegetation = true,
    }
    plants[#plants + 1], cell.solids[#cell.solids + 1] = log, log
end

-- Bark with a broken end, the stubs of its branches and moss on top.
function Fallen.draw(g, x, y, z, log, detail)
    local half, r, color = log.w / 2, log.d / 2, bark[log.variant % #bark + 1]
    local dx, dz, sides = half * log.cos, -half * log.sin, detail == 0 and 9 or 5
    local a, b = log.from - log.y + y + 0.8 * r, log.to - log.y + y + 0.7 * r
    g:tube(x - dx, a, z - dz, x + dx, b, z + dz, r, 0.72 * r, sides, color)
    if detail > 0 then return end
    g:tube(x - 1.004 * dx, a, z - 1.004 * dz, x - 0.98 * dx, a, z - 0.98 * dz, 0.8 * r, 0.8 * r, sides, inside)
    g:tube(x - 0.75 * dx, a + 0.17 * r + 0.13 * (b - a), z - 0.75 * dz, x + 0.4 * dx, b + 0.13 * r - 0.3 * (b - a), z + 0.4 * dz,
           0.9 * r, 0.7 * r, sides, moss)
    for i = 1, 5 do
        local t, turn = -0.6 + 0.29 * i, log.variant + i * 2.4
        local u, v, h = x + t * dx, z + t * dz, a + (b - a) * (t + 1) / 2
        local out = (0.5 + 0.3 * sin(turn * 3)) * cos(turn)
        Wood.branch(g, u, h, v, u + out * log.sin + 0.1 * dx, h + 0.35 + 0.25 * sin(turn), v + out * log.cos + 0.1 * dz, 0.045, color)
    end
end

return Fallen
