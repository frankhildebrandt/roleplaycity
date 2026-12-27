local Levels = require("games.linden.levels")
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
    return function(renderer, _, player, height)
        for _, lamp in ipairs(fixtures) do
            local dy = height and lamp.y - height - 2.9 or 0
            if (lamp.x - player.x)^2 + (lamp.z - player.z)^2 + 5 * dy^2 < range^2 then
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

function Lamps.station(objects, first)
    local office = illuminate(Lamps.fixtures(objects, first, "polizei_deckenlicht"), 7, 0.12, 4.85, 0xffd69f, 0.475)
    local cells = illuminate(Lamps.fixtures(objects, first, "polizei_zellenlicht"), 5.2, 0.10, 4.12, 0xffe6bc, 0.38)
    return function(renderer, cell, player)
        local level = player.state and player.state.floor
        local height = objects.height(player.x, player.z) + Levels.rise(objects, level, player.x, player.z)
        office(renderer, cell, player, height)
        cells(renderer, cell, player, height)
    end
end

return Lamps
