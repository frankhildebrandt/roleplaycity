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

local function nearer(a, b)
    return a.distance < b.distance
end

-- All venues share eight point lights. Keep the nearest fixtures in each player's view.
local function lighting(lamps, colour)
    return function(renderer, _, player)
        for _, light in ipairs(lamps) do
            light.distance = (light.x - player.x)^2 + (light.z - player.z)^2
        end
        table.sort(lamps, nearer)
        for i = 1, 8 do
            local light = lamps[i]
            if light.distance > 40^2 then break end
            renderer:light(light.x, light.y, light.z, light.radius, colour, light.power)
        end
    end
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
    return lighting(lamps, design.light)
end
