local Lamps = require("games.linden.placements.lamps")
local rooms = require("games.linden.placements.mode.haus.raeume")
local designs = {
    {name = "fundstueck", light = 0xffe6c6},
    {name = "wind", light = 0xffd69a},
    {name = "seide", light = 0xffe1b5},
    {name = "havn", light = 0xffd4a0},
}

-- Keep every fixture on the same storey, including when a group spans terrain samples.
local function storey(objects, origin)
    local group = objects:group(origin)
    local floor = (origin.y or objects.height(origin.x, origin.z)) + (origin.lift or 0)
    local site = {world = objects}
    function site:place(id, offset)
        local u, v = offset.x or 0, offset.z or 0
        local x = group.x + group.c * u + group.s * v
        local z = group.z - group.s * u + group.c * v
        return group:place(id, {
            x = u, z = v, yaw = offset.yaw, scale = offset.scale,
            lift = floor - objects.height(x, z) + (offset.lift or 0),
        })
    end
    return site
end

-- Threshold at (0, 0), 3 m clear width, 2.80 m sliding leaves fitted by haustueren.
return function(objects, origin, style)
    local design = assert(designs[style], "Unknown clothing store design")
    local site = storey(objects, origin)
    local lamps = {}
    local function lamp(id, x, z, lift, radius, power)
        local item = site:place("mode_haus_" .. id, {x = x, z = z, lift = lift})
        lamps[#lamps + 1] = {x = item.x, y = item.y - 0.06, z = item.z, radius = radius, power = power}
    end
    site:place("mode_haus_" .. design.name, {})
    site:place("mode_haus_schrift_" .. design.name, {z = -0.16, lift = 3.1})
    for _, x in ipairs({-5.5, 5.5}) do lamp("strahler", x, -0.94, 2.87, 4.1, 0.6) end
    for _, z in ipairs({-3.85, -9.35}) do
        for _, x in ipairs({-6.25, 0, 6.25}) do lamp("licht_" .. design.name, x, z, 3.04, 6.84, 0.46) end
    end
    rooms(site, design.name, lamp)
    return Lamps.all(lamps, design.light)
end
