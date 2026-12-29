local Buckets = require("engine.world.buckets")
local Lanes = require("games.linden.island.lanes")
local abs, min, max = math.abs, math.min, math.max
local yards, paths = Buckets.new(64), Buckets.new(32)
local north, south, taper = math.huge, -math.huge, 18
local Grounds = {}

-- The same footprint defines the level terrain, maintained lawn and local place name.
-- Paving includes a complete terrain cell around the threshold and joins the verge.
local function yard(id, x, z, rx, rz, paving)
    local site = {x = x, z = z, rx = rx, rz = rz}
    Grounds[id] = site
    north, south = min(north, z-rz-taper), max(south, z+rz+taper)
    yards:add(site, x-rx-taper, z-rz-taper, x+rx+taper, z+rz+taper)
    for _, p in ipairs(paving) do
        north, south = min(north, p[2]), max(south, p[4])
        paths:add(p, unpack(p))
    end
end

yard("windhuf", -1265, 1750, 17, 26, {
    {-1300, 1738, -1276, 1746}, {-1280, 1732, -1252, 1750},
})
yard("renette", -976, 2214, 16, 20, {
    {-966, 2202, -936, 2210}, {-988, 2196, -962, 2214},
})
yard("farbenrain", 606, 1156, 20, 18, {
    {610, 1114, 618, 1168}, {606, 1140, 622, 1150}, {608, 1150, 620, 1168},
})
yard("luettentanz", 906, 1730, 16, 18, {
    {870, 1726, 916, 1734}, {894, 1714, 916, 1722}, {898, 1722, 916, 1738},
})
yard("klinkensiel", 1518, 2528, 25, 22, {
    {1510, 2502, 1518, 2528}, {1498, 2514, 1534, 2528}, {1520, 2528, 1528, 2550},
})

local function edge(site, x, z)
    return max(abs(x - site.x) - site.rx, abs(z - site.z) - site.rz)
end

function Grounds.surface(x, z)
    if z < north or z > south then return end
    local list = paths:at(x, z)
    if list then
        for _, p in ipairs(list) do
            if x >= p[1] and x <= p[3] and z >= p[2] and z <= p[4] then return "town" end
        end
    end
    local near = yards:at(x, z)
    if near and edge(near[1], x, z) <= 0 then return "garden" end
end

-- The gate crest is dry and flush with both banks. Keep the bed below the water sheet.
function Grounds.grade(height, fade, sea)
    local levels = {}
    for _, target in ipairs(require("games.linden.places.marsh")) do
        local site = Grounds[target.id]
        levels[site] = site == Grounds.klinkensiel and sea + 1.55 or height(site.x, site.z)
    end
    return function(x, z)
        local y, distance = height(x, z)
        if z < north or z > south then return y, distance end
        local near = yards:at(x, z)
        if not near then return y, distance end
        local site = near[1]
        local blend = 1 - fade(edge(site, x, z) / taper)
        local level = levels[site]
        if distance < 0 then
            level = sea - 1.8
        elseif blend > 0 then
            blend = blend * fade((Lanes.nearest(x, z, true) - 2.5) / 6)
        end
        return y + (level - y) * blend, distance
    end
end

return Grounds
