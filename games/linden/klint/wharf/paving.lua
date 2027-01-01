local Site = require("games.linden.klint.wharf.site")
local clip = require("games.linden.klint.lanes.clip")
local M = require("games.linden.scenery.materials")
local coping, flags, setts = M.flags + 0x8f8b80, M.flags + 0x77746b, M.pavers + 0x6e5d50
local breaks = {Site.quay, Site.front, Site.road, 11544, Site.back}
local steps, road, walk = 30, 3.5, 1.5

local function at(x) return function() return x end end

-- Broad flags lead along the quay and up to the gate. Small setts fill the rest.
local zones = {
    {Site.west, Site.east, Site.quay, Site.quay + 0.95, coping},
    {at(403.7), at(412.3), Site.quay + 0.95, Site.road, flags},
    {Site.west, Site.east, Site.quay + 0.95, Site.back, setts},
}

-- Cut the road and its round end out of the forecourt. The kerb covers the rim of the gap.
local function gap(cut)
    local r, round = road + 0.9, {}
    for i = 1, 24 do
        local a = -i * math.pi / 12
        round[i] = {x = Site.x + r * math.cos(a), z = Site.road + r * math.sin(a)}
    end
    cut(round, true)
    cut({{x = Site.x - r, z = Site.road}, {x = Site.x - r, z = Site.back + 1},
         {x = Site.x + r, z = Site.back + 1}, {x = Site.x + r, z = Site.road}}, true)
end

-- One batch per tile carries the eye and the feet over the same faces.
local function batch(height)
    local tiles = {}
    local function emit(a, b, c, color)
        local x = 48 * math.floor((a.x + b.x + c.x) / 144 + 0.5)
        local z = 48 * math.floor((a.z + b.z + c.z) / 144 + 0.5)
        local key = x .. "," .. z
        local tile = tiles[key] or {x = x, y = 0, z = z, yaw = 0, faces = {}}
        tiles[key] = tile
        local h, k, l = Site.level(a.z), Site.level(b.z), Site.level(c.z)
        height:tri(a.x, h, a.z, b.x, k, b.z, c.x, l, c.z, color)
        tile.faces[#tile.faces + 1] = {a.x - x, h, a.z - z, b.x - x, k, b.z - z, c.x - x, l, c.z - z, color}
    end
    return emit, tiles
end

-- The kerb turns around the end of the road and drops to a low lip in front of the gate.
local function kerb(own)
    local function point(i)
        local a = i * math.pi / steps
        local dx, dz = math.cos(a), -math.sin(a)
        local back = Site.level(Site.road + (road + walk) * dz) + 0.012
        return {x = Site.x + road * dx, z = Site.road + road * dz, nx = dx, nz = dz, h = (back - 0.041) / 0.131}
    end
    for i = 1, steps do
        local a, b = point(i - 1), point(i)
        own({x = (a.x + b.x) / 2, y = 0, z = (a.z + b.z) / 2, yaw = 0, edge = 1, a = a, b = b})
    end
end

return function(height, own)
    local cut = clip(24)
    local emit, tiles = batch(height)
    gap(cut)
    local function lay(left, right, top, bottom, color)
        for _, piece in ipairs(cut({{x = left(top), z = top}, {x = left(bottom), z = bottom},
                                    {x = right(bottom), z = bottom}, {x = right(top), z = top}})) do
            for i = 3, #piece do emit(piece[1], piece[i - 1], piece[i], color) end
        end
    end
    for _, zone in ipairs(zones) do
        local left, right, top, bottom, color = unpack(zone)
        for i = 2, #breaks do
            local from, to = math.max(top, breaks[i - 1]), math.min(bottom, breaks[i])
            if from < to then
                lay(left, at(Site.x), from, to, color)
                lay(at(Site.x), right, from, to, color)
            end
        end
    end
    for _, tile in pairs(tiles) do own(tile) end
    kerb(own)
end
