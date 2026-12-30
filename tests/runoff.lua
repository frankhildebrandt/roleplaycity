-- Every reach of a gutter ends at a drain, water runs downhill to it, and downpipes let go of the rain at the wall.
local Game = require("games.linden")
local world = require("engine.world").new(Game.layout)
local Gutters = require("games.linden.island.streets.gutters")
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
        assert(rest < way and rest >= 0 or way < rest and way >= 0)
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

local reaches, drains = 0, 0
for x = -240, 240, 48 do
    for z = -144, 144, 48 do
        for _, reach in ipairs(Gutters.tiles:at(x + 24, z + 24) or {}) do
            reaches = reaches + 1
            assert(reach.drains[1] or reach.drains[2])
            for i, at in ipairs({reach.points[1], reach.points[#reach.points]}) do
                if reach.drains[i] then
                    drains = drains + 1
                    assert(at[1] % Gutters.spacing == 0)
                end
            end
        end
    end
end
assert(reaches > 40 and drains > reaches)
eye = {x = 900, z = 900}
draw(1, 1)
draw(1, 1)
assert(live <= 2, "Distant water stays loaded")
Geometry = original
print(("runoff: %d tiles, %d strips, %d drops, %d reaches"):format(built, gutters, drops, reaches))
print("PASS runoff")
