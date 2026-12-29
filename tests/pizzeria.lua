local Game = require("games.linden")
local Levels = require("games.linden.levels")
local target = assert(require("games.linden.island.atlas").targets.pizzeria)
local world = require("engine.world").new(Game.layout)
local player = Game.spawn(1, "Mira")
Game.prepare(world)
Game.updateDoors(world, {player}, 0, Game.radius)

-- Local coordinates are measured across the facade and inwards from the threshold.
local function point(x, depth, y)
    return {x = target.origin.x + depth, z = target.origin.z + x, y = y or 1.64}
end

local function solid(x, depth, level)
    local p = point(x, depth)
    assert(Levels.view(world, level):blocked(p.x, p.z, Game.radius), ("Gap %.2f / %.2f"):format(x, depth))
end

local function shell()
    for i = -90, 90 do
        solid(i/10, 0)
        solid(i/10, 15.26)
    end
    for i = 0, 152 do
        solid(-8.85, i/10)
        solid(8.85, i/10)
    end
    for _, x in ipairs({-6.85, -3.27, 3.27, 6.85}) do
        assert(world:trace(point(x, -1), point(x, .41)) == 1)
        assert(world:trace(point(x, -1, .6), point(x, .41, .6)) < 1)
    end
    solid(1.29, 7.30)
    solid(1.26, 10.36)
    solid(-5.61, 14.67)
    solid(1.21, 14.75)
    solid(8.21, 13.41)
    solid(-2.7, 5.42, 1)
    solid(2.717, 13.32, 1)
    solid(-.19, 9.51, 1)
    assert(world:trace(point(1.29, 6), point(1.29, 8.19)) == 1)
    assert(world:trace(point(-2, 8.76), point(-2, 8.76, -1.05)) < 1)
    assert(world:trace(point(0, 5), point(0, 5, 6)) < 1)
end

shell()
require("tests.pizzeria.site")(world, target)
require("tests.pizzeria.walk")(world, player, target, point)
local seats = require("tests.pizzeria.seats")
seats(world, point, 0)
seats(world, point, 1)
print("Checked Glutmöwe entrance, five sliding doors, stairs both ways and 28 usable seats")
