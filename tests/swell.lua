-- The sea is as rough as the weather above it, and the boats at the piers ride on it.
local Cells = require("games.linden.environment.cells")
local Fronts = require("games.linden.environment.fronts")
local View = require("games.linden.environment.view")
local Weather = require("games.linden.environment.weather")
local rule = require("games.linden.environment.config").fronts
local waves = require("games.linden.diving.waves")
local Coast = require("games.linden.scenery.coast")
require("games.linden.klint.ferry_port")
local Moorings = require("games.linden.scenery.coast.moorings")
local boat = require("games.linden.scenery.coast.boat")
local sun = Weather.types.sun

-- A thunderstorm with a radius of 700 m that crosses the open water in front of the eastern beach.
local function climate(seconds, viewer)
    local cell = {kind = 2, born = 0, stop = 900, x = 1600, z = -2110, vx = 6, vz = 0, radius = 700, power = 1}
    return {seconds = seconds, weather = viewer or sun, base = sun, cells = {cell}}
end

local function spread(x, z, make)
    local low, high = math.huge, -math.huge
    for i = 0, 240 do
        local y = waves(x, z, make(300 + i / 4))
        low, high = math.min(low, y), math.max(high, y)
    end
    return high - low
end

-- Below the storm the sea is rough, two kilometres on it is as calm as without any cell.
local rough, calm = spread(3440, -2110, climate), spread(5600, -2110, climate)
local still = spread(5600, -2110, function(seconds) return {seconds = seconds, weather = sun} end)
print(("swell of the open sea: %.2f m below the storm, %.2f m beside it"):format(rough, calm))
assert(rough > 1.5 * calm and calm == still, "The sea ignores the weather above it")

-- Neither the weather of the viewer nor the way across the edge of the cell leaves a step in the water.
local steepest = 0
for x = 3300, 6000 do
    local here, storm = waves(x, -2110, climate(300)), climate(300, Weather.types.storm)
    assert(here == waves(x, -2110, storm), "Two viewers see different waves")
    local before = Cells.at(storm, x - 1, -2110)
    steepest = math.max(steepest, math.abs(here - waves(x, -2110, {seconds = 300, weather = before})))
end
print(("swell across the edge of the cell: %.4f m between two metres"):format(steepest))
assert(steepest < 0.01, "The sea has an edge below the cell")

-- A picture knows only the nearest cells. None of the others reaches the water around the viewer.
local kept
for seconds = 2000, 12000, 97 do
    local now = {seconds = seconds, weather = sun, base = sun, cells = Fronts.new(rule, 137):read(seconds, 1)}
    if #now.cells > View.most then
        for _, region in ipairs(rule.regions) do
            local shown = #View.fronts(now, region.x, region.z) / 12
            assert(shown == View.most)
            local near = {}
            for i, cell in ipairs(now.cells) do
                local x, z = Cells.place(cell, math.min(seconds, cell.stop))
                near[i] = {cell = cell, gap = math.sqrt((x - region.x)^2 + (z - region.z)^2) - cell.radius}
            end
            table.sort(near, function(a, b) return a.gap < b.gap end)
            for i = 1, #near do near[i] = i <= shown and near[i].cell or nil end
            local all = Cells.at(now, region.x + 125, region.z)
            local few = Cells.at({seconds = seconds, base = sun, cells = near}, region.x + 125, region.z)
            for i = 1, 4 do assert(math.abs(all[i] - few[i]) < 0.001, "A cell is missing in the picture") end
            kept = true
        end
    end
end
assert(kept, "There were never more cells than a picture takes")

-- The outline of the boat from boat.lua, once along the rail and once at the ends of the yard.
local rail = {{-1.67, 1.06, -5}, {1.67, 1.06, -5}, {-2.03, 1.08, -3.4}, {2.03, 1.08, -3.4}, {-2.01, 1.16, 1.6},
              {2.01, 1.16, 1.6}, {-1.31, 1.39, 4}, {1.31, 1.39, 4}, {0, 1.68, 5.4}}
local yard = {{-2.3, 5.55, -2.13}, {2.3, 5.55, -2.13}}
local pier = -4.8 + 1.94

local function across(site, x, z)
    return (x - site.x) * math.cos(site.yaw) - (z - site.z) * math.sin(site.yaw)
end

-- How far the boat moves, how much of its side stays above the water and how much room is left to the pier.
local function sail(site, weather)
    local low, high, lean, free, room = math.huge, -math.huge, 0, math.huge, math.huge
    for i = 0, 1200 do
        local now = {seconds = i / 4, weather = weather}
        local ride = Moorings.ride(site, now)
        low, high = math.min(low, ride.y), math.max(high, ride.y)
        lean = math.max(lean, math.abs(math.deg(ride.pitch)), math.abs(math.deg(ride.roll)))
        for _, part in ipairs({rail, yard}) do
            for _, p in ipairs(part) do
                local x, y, z = Moorings.point(ride, unpack(p))
                free = math.min(free, y - site.y - waves(x, z, now))
                room = math.min(room, across(site, x, z) - pier)
            end
        end
    end
    return high - low, lean, free, room
end

-- The boats of the two piers and the ferries of Südhafen and Klint.
local boats, ferries = {}, {}
for _, site in ipairs(Moorings) do table.insert(site.hull == boat and boats or ferries, site) end
assert(#boats == 2 and #ferries == 2, "A pier lost its boat")
local open = setmetatable({x = 3345, y = -3, z = -2110, yaw = 0.4}, {__index = boats[1]})
local wild = sail(open, Weather.types.storm)
for i, site in ipairs(boats) do
    for _, kind in ipairs({"sun", "clouds", "rain", "storm"}) do
        local lift, lean, free, room = sail(site, Weather.types[kind])
        print(("boat %d in %s: lift %.3f m, lean %.1f, side above water %.2f m, room to the pier %.2f m"):format(
            i, kind, lift, lean, free, room))
        assert(lift > 0.02 and lift < 0.2 and lean > 0.2 and lean < 3, "A boat in the harbour is stiff or wild")
        assert(free > 0.8 and room > 0.4, "A boat sinks or hits the pier")
        assert(wild > 4 * lift, "The harbour is as rough as the open coast")
    end
end

-- The solid box of each boat stays level at its berth, and the scenery no longer draws the boat itself.
for _, site in ipairs(boats) do
    local cell = {x = 48 * math.floor(site.x / 48 + 0.5), z = 48 * math.floor(site.z / 48 + 0.5), solids = {}}
    Coast.populate(cell)
    local found
    for _, box in ipairs(cell.solids) do found = found or box == site end
    assert(found and site.h == 3.4 and site.y == -3 and not site.draw, "The boat lost its solid box")
    for _, item in ipairs(cell.coast or {}) do assert(item ~= site, "The boat is drawn twice") end
end

-- A ferry moves, but its gangway always meets the deck and hardly gets steeper.
for i, site in ipairs(ferries) do
    for _, kind in ipairs({"sun", "storm"}) do
        local low, high, turned = math.huge, -math.huge, 0
        for step = 0, 1200 do
            local ride = Moorings.ride(site, {seconds = step / 4, weather = Weather.types[kind]})
            local x, y, z, yaw, pitch = site.links[1].place(site, ride)
            local gangway = {x = x, y = y, z = z, yaw = yaw, pitch = pitch, roll = 0}
            local _, tip = Moorings.point(gangway, 0, site.rise, -20)
            local _, edge = Moorings.point(ride, 0, 2, 4.35)
            assert(math.abs(tip - edge) < 0.01, "The gangway leaves the ferry")
            low, high, turned = math.min(low, ride.y), math.max(high, ride.y), math.max(turned, math.abs(pitch))
        end
        print(("ferry %d in %s: lift %.3f m, gangway %.2f degrees"):format(i, kind, high - low, math.deg(turned)))
        assert(high - low > 0.01 and high - low < 0.4 and math.deg(turned) < 1.5, "A ferry is stiff or wild")
    end
end

-- Without a boat in reach nothing is computed. Each boat brings its two ropes, and they reach their cleats.
local original, built = Geometry, 0
Geometry = {new = function()
    built = built + 1
    return setmetatable({}, {__index = function() return function() end end})
end}
local moorings, drawn = Moorings.new(), 0
local renderer = {draw = function() drawn = drawn + 1 end}
local site, now = boats[1], {seconds = 5, weather = sun}
moorings:update(now, {x = 0, z = 0}, 240, 1)
moorings:draw(renderer)
assert(built == 0 and drawn == 0)
for _ = 1, 3 do moorings:update(now, {x = site.x + 20, z = site.z}, 240, 1) end
moorings:draw(renderer)
moorings:draw(renderer)
assert(built == 3 and drawn == 6, "Every picture builds the boat again")
Geometry = original
print("Local swell, shared waves, seamless cells and riding boats passed")
