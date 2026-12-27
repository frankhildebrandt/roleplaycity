local Lamps = {}

-- Use the transformed fixtures in the current group, including in rotated demos.
function Lamps.fixtures(objects, first, id)
    local fixtures = {}
    for i = first, #objects.all do
        local item = objects.all[i]
        if item.shape.id == id then fixtures[#fixtures + 1] = item end
    end
    return fixtures
end

local function illuminate(fixtures, range, drop, radius, color, power)
    return function(renderer, _, player)
        for _, lamp in ipairs(fixtures) do
            if (lamp.x - player.x)^2 + (lamp.z - player.z)^2 < range^2 then
                renderer:light(lamp.x, lamp.y - drop, lamp.z, radius, color, power)
            end
        end
    end
end

function Lamps.showroom(objects, first)
    return illuminate(Lamps.fixtures(objects, first, "autohaus_ringlicht"), 45, 0, 6.35, 0xffddaa, 0.39)
end

function Lamps.shop(fixtures)
    return illuminate(fixtures, 25, 0, 4.7, 0xffe6b3, 0.44)
end

return Lamps
