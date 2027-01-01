local Materials = require("games.linden.scenery.materials")
local Frame = require("games.linden.scenery.city.frame")
local Cycles = require("games.linden.scenery.city.cycles")
local Hoop = require("games.linden.scenery.city.cycle.hoop")
local clipped = require("games.linden.scenery.gardens.hedge")
local gravel, kerb = Materials.gravel + 0xa9a08e, Materials.concrete + 0x9a9385
local soil, leaves = Materials.soil + 0x634936, Materials.leaves + 0x4c6a3a
local planks = Materials.planks + 0x7d5f45
local height = 0.86

local function frame(k)
    local b = k.b
    return Frame.new(k.g, {x = 0, z = 0}, {x = b.x, y = b.y, z = b.z, yaw = b.facing == 1 and 0 or math.pi}, k.detail)
end

-- A clipped hedge in a narrow bed, close to the wall and below the sills.
local function hedge(k, x, z, width, seed, degrees)
    if k.detail > 1 then
        local along = degrees and 0.7 or width
        return k:box(x, height / 2, z, along, height, degrees and width or 0.7, leaves)
    end
    k:box(x, 0, z, degrees and 0.7 or width + 0.1, 0.1, degrees and width + 0.1 or 0.7, soil)
    local site = {width = width, h = height, paint = seed, seed = seed, point = function(_, u) return u, 0 end}
    clipped(frame(k):at(x, 0, z, degrees), site, function() return k.b.y end)
end

-- Pebbles keep the rain off the plaster where no pavement meets the wall.
local function drip(k, p)
    for s = -1, 1, 2 do
        k:box(s * (p.w / 2 + 0.4), 0, 0, 0.66, 0.13, p.d + 0.14, gravel)
        k:box(s * (p.w / 2 + 0.755), 0, 0, 0.05, 0.19, p.d + 0.14, kerb)
    end
end

local lids = {0x33393a, 0x2f5a85, 0xc59a2e}

local function bin(k, x, z, color)
    k:box(x, 0.49, z, 0.5, 0.86, 0.52, 0x3d4546)
    k:box(x, 0.95, z + 0.01, 0.54, 0.07, 0.6, color)
    if k.detail > 0 then return end
    k:box(x, 0.97, z - 0.3, 0.4, 0.05, 0.05, 0x2a2f30)
    for s = -1, 1, 2 do k:tube(x + s * 0.19, 0.1, z - 0.22, x + s * 0.26, 0.1, z - 0.22, 0.1, 0.1, 8, 0x202425) end
end

-- Dustbins for the whole house stand on a slab beside the back door, half hidden by boards.
local function refuse(k, p)
    local x, z = -2 * p.column - 0.15, p.d / 2
    if k.detail > 1 then return k:box(x, 0.55, z + 0.57, 3, 1.1, 1, planks) end
    k:box(x, 0, z + 0.57, 3, 0.1, 1, kerb)
    for i = 0, 3 do bin(k, x - 1.05 + i * 0.68, z + 0.44, lids[({1, 1, 2, 3})[i + 1]]) end
    for s = -1, 1, 2 do k:box(x + s * 1.46, 0.6, z + 0.57, 0.07, 1.2, 1, planks) end
    k:box(x - 0.72, 0.62, z + 1.03, 1.44, 1.1, 0.05, planks)
end

-- Two hoops along the wall. At every other house somebody is at home.
local function cycles(k, p)
    local stand, z = frame(k), p.d / 2 + 0.38
    local first, second = stand:at(6.35, 0, z), stand:at(8.1, 0, z)
    Hoop.rack(first)
    if k.b.seed % 4 < 2 then return Cycles.locked(second, {seed = k.b.seed % 97}) end
    Hoop.rack(second)
end

-- Everything stays inside the footprint, where nobody can walk. The middle of the courtyard side keeps free
-- for the things people leave there.
return function(k, back, p)
    local z, side = p.d / 2 + 0.52, p.hedged and 1 or -1
    hedge(k, -5.6, z, 6.2, k.b.seed % 31)
    hedge(back, 6.75, z, 4, k.b.seed % 29)
    hedge(k, side * (p.w / 2 + 0.42), -1.2, 7.4, k.b.seed % 23, 90)
    hedge(k, -side * (p.w / 2 + 0.42), 3.6, 4.2, k.b.seed % 23, 90)
    refuse(back, p)
    if k.detail > 1 then return end
    drip(k, p)
    cycles(k, p)
end
