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

-- Submit every lamp in every frame. The renderer fades and sorts them, so no room has to count its lights.
function Lamps.all(lamps, color)
    return function(renderer)
        for _, lamp in ipairs(lamps) do
            renderer:light(lamp.x, lamp.y, lamp.z, lamp.radius, lamp.color or color, lamp.power, lamp.open)
        end
    end
end

-- Hang one light below each fixture of a kind.
local function below(fixtures, drop, radius, color, power, lamps)
    lamps = lamps or {}
    for _, item in ipairs(fixtures) do
        lamps[#lamps + 1] = {x = item.x, y = item.y - drop, z = item.z, radius = radius, color = color, power = power}
    end
    return lamps
end

function Lamps.showroom(objects, first)
    return Lamps.all(below(Lamps.fixtures(objects, first, "autohaus_ringlicht"), 0, 6.35, 0xffddaa, 0.39))
end

function Lamps.shop(fixtures)
    return Lamps.all(below(fixtures, 0, 4.7, 0xffe6b3, 0.44))
end

function Lamps.station(objects, first)
    local lamps = below(Lamps.fixtures(objects, first, "polizei_deckenlicht"), 0.12, 4.85, 0xffd69f, 0.475)
    below(Lamps.fixtures(objects, first, "polizei_zellenlicht"), 0.10, 4.12, 0xffe6bc, 0.38, lamps)
    return Lamps.all(lamps)
end

return Lamps
