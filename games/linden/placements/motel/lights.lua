local Lamps = require("games.linden.placements.lamps")

-- Place the lights in the same transformed frame as the meshes.
return function(objects, first)
    local items = objects.all
    local lamps = {}
    local function lamp(item, dy, forward, radius, color, power)
        lamps[#lamps + 1] = {
            x = item.x + item.s * forward, y = item.y + dy, z = item.z + item.c * forward,
            radius = radius, color = color, power = power,
        }
    end
    for i = first, #items do
        local item = items[i]
        local id = item.shape.id
        if id == "motel_leuchtschild" then
            for _, side in ipairs({-1, 1}) do lamp(item, 3.91, side * 1.35, 3.85, 0xffdc98, 0.82) end
        elseif id == "motel_treppenschild" then lamp(item, -2.05, 2.84, 6.58, 0xffca80, .33)
        elseif id == "motel_rezeptionsschild" then lamp(item, -.47, .473, 5.84, 0xffd798, .53)
        elseif id == "motel_pendelleuchte" then lamp(item, -0.769, 0, 5.15, 0xffdbac, 0.335)
        elseif id == "motel_wandleuchte" then lamp(item, -0.095, 0.395, 2.47, 0xffcf87, 0.438)
        elseif id == "motel_tischlampe" then lamp(item, 0.387, 0.248, 2.34, 0xffcc81, 0.462) end
    end
    return Lamps.all(lamps)
end
