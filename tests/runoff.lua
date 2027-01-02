-- Water in the gutters of both towns runs downhill and around corners to a drain, and downpipes let go of the rain at
-- the wall.
local Game = require("games.linden")
local world = require("engine.world").new(Game.layout)
local Gutters = require("games.linden.island.streets.gutters")
local Klint = require("games.linden.klint.gutters")
local covered = require("games.linden.klint.expressway.route").deck
local water = require("games.linden.scenery.runoff.gutters")
local Surface = require("games.linden.island.streets.surface")
local Terrain = require("games.linden.island.terrain")
local Runoff = require("games.linden.scenery.runoff")
local live, meshes, calls = 0, {}, 0
local original = Geometry
Geometry = {new = function()
    live = live + 1
    local g = {drops = {}, strips = {}, rings = 0}
    function g:vertexCount() return 3 * #self.drops + 6 * #self.strips end
    function g:upload() meshes[#meshes + 1] = self end
    function g:release() live = live - 1 end
    function g:drop(x, y, z, dx, dy, dz, phase, life, width, spread, cover, rain)
        assert(rain and phase >= 0 and phase < 1 and life > 0 and life < 1 and cover <= 1)
        table.insert(self.drops, {x, y, z})
    end
    function g:ripple(_, _, _, _, _, _, _, rain) assert(rain); self.rings = self.rings + 1 end
    function g:stream(...) table.insert(self.strips, {...}) end
    return g
end}
local renderer = {particles = function() end, runoff = function() calls = calls + 1 end}
local runoff, eye = Runoff.new(), {x = -108, z = 40}
local function draw(rain, wet, snow) runoff:draw(renderer, world, eye, {weather = {1, rain, 0, wet}, snow = snow}) end

draw(0, 0)
draw(1, 1, 0.2)
assert(calls == 0 and live == 0, "Water without rain")
for _ = 1, 40 do draw(1, 1) end
assert(calls == 40 and #meshes > 2 and #meshes < 12, "Tiles near the camera: " .. #meshes)
local built = #meshes
draw(0, 0.4)
assert(#meshes == built and calls == 41, "The water stops with the rain")

-- Strips lie just above the gutter or the pavement and never lead uphill.
local ground, gutters, drops = Terrain.sampler(true), 0, 0
for _, g in ipairs(meshes) do
    drops = drops + #g.drops
    for _, s in ipairs(g.strips) do
        local x, y, z, tx, ty, tz, ax, az, way, rest, share, last = unpack(s)
        assert(rest <= way and rest >= 0 or way < rest and way >= 0)
        assert(share >= 0 and share <= 1 and last >= 0 and last <= 1)
        assert(y - ground(x, z) > 0.005 and y - ground(x, z) < 0.15, "Water in the air")
        if y - ground(x, z) < 0.0105 then
            gutters = gutters + 1
            local high, low = way > rest and y or ty, way > rest and ty or y
            assert(high > low - 0.05, "Water runs uphill")
            assert(math.abs(Surface.lift(x + ax / 2, z + az / 2) - Surface.channel) < 0.0001, "Water beside the gutter")
        end
    end
end
assert(gutters > 20 and drops > 200, ("%d strips, %d drops"):format(gutters, drops))

-- The water of a town from tile to tile: nowhere uphill or on the pavement, and every run ends at the iron of a drain.
local function flow(channels, lift, x1, z1, x2, z2)
    local found, ends = {}, 0
    local g = {stream = function(_, x, y, z, tx, ty, tz, ax, az, way, rest, share, last)
        assert(way >= rest and ty <= y + 0.03, ("Water runs uphill at %.1f, %.1f"):format(x, z))
        assert(last >= share, "Water is lost on the way")
        assert(lift(x + 0.3 * ax, z + 0.3 * az) < 0.06, ("Water on the pavement at %.1f, %.1f"):format(x, z))
        found[#found + 1] = {x, z, tx, tz, share, last}
        if rest > 0.001 or way < 0.001 then return end
        ends = ends + 1
        for side = -1, 1, 2 do
            for _, p in ipairs(channels.drains:at(tx + 24 + side * 0.6, tz + 24 + side * 0.6) or {}) do
                if math.sqrt((p.x - tx)^2 + (p.z - tz)^2) < channels.look.grate + 0.01 then return end
            end
        end
        error(("No drain at %.1f, %.1f"):format(tx, tz))
    end}
    for x = x1, x2, 48 do for z = z1, z2, 48 do water(g, {x = x, z = z}) end end
    return found, ends
end

-- Water passes the middle of a rounded corner.
local function rounds(found, x, z)
    for _, s in ipairs(found) do
        if (s[1] - x)^2 + (s[2] - z)^2 < 0.3^2 and s[5] > 0.2 then return true end
    end
end

local town, outlets = flow(Gutters.channels, Surface.lift, -3600, -2112, 3600, 3600)
local city, sinks = flow(Klint.channels(), world.terrain.height, -384, 11568, 1104, 13104)
assert(outlets > 300 and sinks > 1000, ("%d and %d ends"):format(outlets, sinks))
local bow = math.sqrt(0.5)
assert(rounds(town, -101.78 - 1.92 * bow, -104.58 - 1.92 * bow) and rounds(town, 113.42 - 1.92 * bow, -36.58 - 1.92 * bow))
assert(rounds(city, 591.3 + 1.2 * bow, 11792.7 - 1.2 * bow) and rounds(city, 495.3 + 1.2 * bow, 11792.7 - 1.2 * bow))

-- Below the expressway only water from outside flows, and it gains nothing there.
local below = 0
for _, s in ipairs(city) do
    if covered(s[1], s[2]) == 9 and covered(s[3], s[4]) == 9 then
        below = below + 1
        assert(s[6] == s[5] or s[6] - s[5] < 0.51)
    end
    assert(not (s[2] == 12175.5 and s[1] > 340 and s[1] < 370), "Rain below the expressway")
end
assert(below > 10 and below < 0.1 * #city)
eye = {x = 900, z = 900}
draw(1, 1)
draw(1, 1)
assert(live <= 2, "Distant water stays loaded")
Geometry = original
print(("runoff: %d tiles, %d strips, %d drops, %d and %d strips in the towns"):format(built, gutters, drops, #town, #city))
print("PASS runoff")
