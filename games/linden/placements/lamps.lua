local Lamps = {}
local fires = setmetatable({}, {__mode = "k"})

-- Rebuild the short list only when the renderer refreshes its fixed fixtures.
function Lamps.collectFires(renderer)
    fires[renderer] = {}
end

function Lamps.flicker(renderer, seconds)
    local list = fires[renderer]
    if not list then return end
    for _, lamp in ipairs(list) do
        local t = seconds + (lamp.x*.173 + lamp.z*.317)%1 * 17
        local heat = 1.08 + .14*math.sin(7.7*t) + .09*math.sin(13.4*t) + .045*math.sin(23.1*t)
        renderer:light(lamp.x, lamp.y, lamp.z, lamp.radius, lamp.color, lamp.power*heat, lamp.open)
    end
end

-- Use the transformed fixtures in the current group, including in rotated demos.
function Lamps.fixtures(objects, first, id)
    local fixtures = {}
    for i = first, #objects.all do
        local item = objects.all[i]
        if item.shape.id == id then fixtures[#fixtures + 1] = item end
    end
    return fixtures
end

-- Standalone previews without a fixture cache still receive all the lights.
function Lamps.all(lamps, color)
    return function(renderer)
        local list = fires[renderer]
        for _, lamp in ipairs(lamps) do
            if lamp.fire and list then
                list[#list+1] = lamp
            else
                renderer:light(lamp.x, lamp.y, lamp.z, lamp.radius, lamp.color or color, lamp.power, lamp.open)
            end
        end
    end
end

-- Add a light to the list, so many metres above a placed fixture and in front of it.
function Lamps.hang(lamps, item, up, forward, radius, color, power, open)
    lamps[#lamps + 1] = {
        x = item.x + item.s*forward, y = item.y + up, z = item.z + item.c*forward,
        radius = radius, color = color, power = power, open = open,
    }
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
