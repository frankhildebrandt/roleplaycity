local Site = require("games.linden.klint.wharf.site")
local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Beach = require("games.linden.scenery.traces.models.beach")
local Spills = require("games.linden.scenery.traces.models.spills")
local Repairs = require("games.linden.scenery.traces.models.repairs")
local Wear = {}
local setts, flags = M.pavers + 0x6e5d50, M.flags + 0x77746b
local polished, soot = M.pavers + 0x887464, M.pavers + 0x4d4138
local trodden = M.flags + 0x605d55
local lime = M.plaster + 0xd2cec0
local iron, slot = M.iron + 0x373c3b, 0x15191a
local outline = {1, 0.86, 1.1, 0.94, 0.8, 1.06, 0.9, 1.14, 0.84, 1.02, 0.92, 1.08}

-- Where many people walk, sit or unload: X, Z, radii, the colour and the paving it fades into.
local patches = {
    {401.6, 11534.5, 1.4, 4.2, polished, setts}, {400.6, 11544.2, 2, 3.6, polished, setts},
    {394.5, 11533.9, 3.6, 0.8, polished, setts}, {395, 11526.8, 5, 1.1, polished, setts},
    {414.6, 11535, 1.2, 4, polished, setts}, {417.6, 11526.6, 2.6, 1.2, polished, setts},
    {420, 11533.1, 1.9, 1.1, soot, setts}, {426.6, 11526.4, 1.1, 1.5, soot, setts},
    {408, 11523.4, 1.7, 1, trodden, flags}, {397, 11524.1, 1.3, 0.7, soot, setts}, {419, 11524.1, 1.3, 0.7, soot, setts},
}

-- Each patch follows the fall of the paving and fades out at its rim.
local function patch(k, p, seed)
    local x, z, rx, rz, color, rim = unpack(p)
    if k.g.vertexColors then color = k.g:vertexColors(color, rim, rim) end
    local n = #outline
    local function point(i)
        local a, r = i * 2 * math.pi / n, outline[(i + seed) % n + 1]
        local u, v = x + rx * r * math.cos(a), z + rz * r * math.sin(a)
        return u - Site.x, Site.level(v) + 0.006, v - Site.road
    end
    local y = Site.level(z) + 0.006
    local u, h, v = point(0)
    for i = 1, n do
        local a, b, c = point(i)
        k:tri(x - Site.x, y, z - Site.road, a, b, c, u, h, v, color)
        u, h, v = a, b, c
    end
end

local function drain(k)
    Paint.sheet(k, 0, 0.008, 0, 0.74, 0.44, iron)
    for i = -4, 4 do Paint.sheet(k, i * 0.07, 0.013, 0, 0.032, 0.34, slot) end
end

local function at(k, x, z, degrees)
    return k:at(x - Site.x, Site.level(z) + 0.001, z - Site.road, degrees)
end

-- One splash with a few drops thrown clear of it, just above the worn patches.
local function splash(k, seed)
    Paint.spot(k, 0, 0.007, 0, 0.05, 0.036, lime, outline)
    for i = 1, 5 do
        local a, r = i * 2.4 + seed, 0.06 + i * 0.016
        Paint.spot(k, r * math.cos(a), 0.007, r * math.sin(a), 0.017 - i * 0.002, 0.012, lime, outline)
    end
end

-- Gulls leave their marks along the railing and below the lamps.
local function gulls(k)
    for i, p in ipairs({{392.6, 11521.3}, {400.4, 11521.5}, {415.3, 11521.3}, {425.2, 11521.4}, {401.4, 11526.5},
                        {414.3, 11526.9}, {396.7, 11524}, {421.4, 11527.4}}) do
        for j = 0, 2 do splash(at(k, p[1] + j * 0.23, p[2] + (i * 3 + j * 5) % 4 * 0.09, i * 71 + j * 40), i + j) end
    end
    for i, p in ipairs({{391, 11522.6}, {416.4, 11522.7}, {424, 11523}}) do Beach.moewentritte(at(k, p[1], p[2], i * 52)) end
end

function Wear.draw(k)
    if k.detail > 1 then return end
    for i, p in ipairs(patches) do patch(k, p, i) end
    for s = -1, 1, 2 do drain(at(k, Site.x + 11 * s, 11524.2)) end
    if k.detail > 0 then return end
    gulls(k)
    Repairs.teerflicken(at(k, 418.4, 11541.2, 24))
    Repairs.schieberdeckel(at(k, 399.3, 11538.2, 12))
    Spills.frachtabrieb(at(k, 424.3, 11530.8, 8))
    Spills.fussspur(at(k, 405.6, 11523.2, 160))
end

return Wear
