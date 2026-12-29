-- Water runs only around the camera, one mesh per fountain, and stays between its basins.
local Fountains = require("games.linden.scenery.fountains")
local Game = require("games.linden")
local world = require("engine.world").new(Game.layout)
local live, made, drawn, drops = 0, 0, 0, {}
local original = Geometry
Geometry = {new = function()
    made, live = made + 1, live + 1
    return {upload = function() end, release = function() live = live - 1 end,
        drop = function(_, x, y, z, dx, dy, dz, phase, life, width, spread, cover)
            drops[#drops + 1] = {x = x, y = y, z = z, x1 = x + dx*life, y1 = y + dy*life - 4.905*life*life, z1 = z + dz*life,
                                 life = life, width = width, spread = spread, cover = cover}
            assert(phase >= 0 and phase < 1)
        end,
        ripple = function(_, x, y, z, _, life, radius) assert(life > 0 and radius > 0 and radius <= 2) end}
end}
local renderer = {particles = function() drawn = drawn + 1 end}
local fountains = Fountains.new()

-- Drops start and land inside the basin and never fall below its water.
local function contained(x, z, source, pool, level)
    for _, drop in ipairs(drops) do
        local from, to = math.sqrt((drop.x-x)^2 + (drop.z-z)^2), math.sqrt((drop.x1-x)^2 + (drop.z1-z)^2)
        assert(from < source and to < pool, "Water leaves the pool")
        assert(drop.y1 > level and drop.life < 1.2 and drop.width <= 0.1 and drop.spread <= 1 and drop.cover <= 1)
    end
end

fountains:draw(renderer, world, {x = 300, z = 0})
assert(made == 0 and drawn == 0, "Water without a fountain")
for i = 0, 3 do fountains:draw(renderer, world, {x = 408 + i, z = 11990}) end
fountains:draw(renderer, world, {x = 440, z = 11990})
assert(made == 1 and live == 1 and drawn == 5, "One mesh has to do")
contained(408, 11976, 4.6, 4.8, 0.45)
assert(#drops > 3000 and #drops < 12000, "Unexpected number of drops: " .. #drops)
fountains:draw(renderer, world, {x = 600, z = 12100})
assert(live == 0 and drawn == 5, "The water stays loaded")

drops = {}
fountains:draw(renderer, world, {x = -9, z = -60})
assert(live == 1 and #drops > 1000 and #drops < 2000, "Water on Alter Markt: " .. #drops)
contained(-9.1, -75.7, 1.95, 2.19, 0.53)
assert(world:height(-9.1, -75.7) == 0, "The water starts at sea level")
Geometry = original

local radius = require("games.linden.klint.park.fountain").radius
assert(world:blocked(408 + radius, 11976, Game.radius) and not world:blocked(408 + radius + 0.5, 11976, Game.radius))
print("PASS fountains")
