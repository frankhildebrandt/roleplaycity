-- Run from the repository root with luajit tests/street_lights.lua.
package.path = "./?.lua;./?/init.lua;" .. package.path

local Environment = require("games.linden.environment")
local weather = require("games.linden.environment.weather").types
local Scenery = require("games.linden.scenery")
local Glimmer = require("games.linden.scenery.glimmer")
local Lanes = require("games.linden.klint.lanes")
local bounds = require("games.linden.klint.plan").bounds
local world = require("engine.world").new(require("games.linden").layout)
local town, streets = {}, {}

-- Isolate the municipal lights and quay shops from the independently fitted venues.
local function include(x, z)
    local c = world.grid:at(x, z)
    if town[c] then return end
    town[c] = {cell = {x = c.x, z = c.z, city = c.city, buildings = c.buildings,
                       quay = c.quay, shops = c.shops, park = c.park}}
end
for x = -48, 48, 48 do include(x, 0) end
require("games.linden.scenery.city.plan")(function(_, x, z) include(x, z) end)
for _, b in ipairs(require("games.linden.island.rows")) do include(b.x, b.z) end
for i = math.floor(bounds.left/48), math.ceil(bounds.right/48) do
    for j = math.floor(bounds.top/48), math.ceil(bounds.bottom/48) do
        local cell = {x = i*48, z = j*48, solids = {}}
        Lanes.populate(cell)
        if cell.lanes then streets[#streets+1] = cell end
    end
end

local function key(x, z)
    return ("%d/%d"):format(math.floor(x*1000+0.5), math.floor(z*1000+0.5))
end

local function collect(climate)
    local lights, renderer = {}, {}
    function renderer:light(x, y, z, radius, rgb, power, open)
        local at = key(x, z)
        assert(not lights[at], "Duplicate light at " .. at)
        assert(radius > 0 and power > 0, "Inactive light submitted at " .. at)
        lights[at] = {x=x, y=y, z=z, radius=radius, rgb=rgb, power=power, open=open}
    end
    Scenery.lights(renderer, town, climate)
    for _, c in ipairs(streets) do Lanes.lights(renderer, c, climate.lamps) end
    return lights
end

local noon, night = collect(Environment.preview(12)), collect(Environment.preview(22))
local inside = 0
for at, lamp in pairs(noon) do
    assert(not lamp.open and lamp.power < night[at].power, at)
    inside = inside + 1
end
assert(inside == 36, "Only the six pendants in each of the six shops stay lit at noon")
require("tests.street_lights.budget")(world, night)

-- Walk both transitions from full daylight towards night. The clock may run in either direction.
local function twilight(hour, direction, sky)
    local previous, steps = noon, 0
    for minute = 0, 120 do
        local climate = Environment.preview(hour + direction*minute/60, minute, sky)
        local now = collect(climate)
        for at, full in pairs(night) do
            local lamp, before = now[at], previous[at]
            local power, last = lamp and lamp.power or 0, before and before.power or 0
            assert(power >= last and power-last < 0.05, "Light jumps at " .. at)
            if lamp then
                assert(lamp.rgb == full.rgb and lamp.radius == full.radius and lamp.y == full.y, at)
                assert(lamp.open == full.open, at)
            end
            if not noon[at] then assert(math.abs(power-full.power*climate.lamps) < 1e-6, at) end
        end
        if climate.lamps > 0 and climate.lamps < 1 then steps = steps + 1 end
        previous = now
    end
    assert(steps > 30)
    for at, full in pairs(night) do assert(previous[at].power == full.power, at) end
    return steps
end
for _, sky in ipairs({"sun", "rain"}) do
    print(("%s: %d minutes of dawn, %d of dusk"):format(sky,
        twilight(7, -1, weather[sky]), twilight(17, 1, weather[sky])))
end
assert(Environment.preview(17.75, 0, weather.rain).lamps > Environment.preview(17.75, 0, weather.sun).lamps)

-- A bridge, an industrial road and a residential lane must remain distinguishable in the rain.
local distant, colors, variants = Glimmer.new(), {}, 0
for _, cell in ipairs(streets) do Lanes.lights(distant, cell, 1) end
for i = 1, #distant, 5 do
    local x, y, z, rgb, power = unpack(distant, i, i+4)
    local lamp = night[key(x, z)]
    assert(lamp.open and lamp.y == y and lamp.rgb == rgb and lamp.power == power)
    if not colors[rgb] then colors[rgb], variants = true, variants+1 end
end
assert(variants >= 4)
require("tests.street_lights.glass")(world, town, streets, night, key, #distant/5)
require("tests.street_lights.mounts")(world, town, bounds)
