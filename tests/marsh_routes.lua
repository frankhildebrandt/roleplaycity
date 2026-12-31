local Game = require("games.linden")
local Lanes = require("games.linden.island.lanes")
local Terrain = require("games.linden.island.terrain")
local routes = {}

function routes.windhuf(walk, open, solid)
    walk(0, -9)
    for i = 0, 2 do
        for sign = -1, 1, 2 do
            if sign == 1 or i < 2 then
                local centre = -11.48 - i*4.1
                for _, offset in ipairs({.75, 1.35}) do
                    local z = centre + sign*offset
                    walk(0, z)
                    walk(sign*4.97, z)
                    walk(0, z)
                end
                solid(sign*1.96, centre-sign*.74)
            end
        end
    end
    walk(0, -24)
    walk(0, -20.2)
    walk(-.88, -20.2)
    open(false)
    walk(-4.2, -20.2)
    solid(-5.57, -19.15)
    walk(0, -20.2)
    walk(0, -7.33)
    walk(11.45, -7.33)
    walk(11.45, -12)
    walk(20, -12)
    walk(20, -23.6)
    solid(15.1, -6.5)
    solid(16.3, -15.1)
    solid(9, -13)
end

function routes.renette(walk, open, solid)
    walk(7.1, 0)
    walk(7.1, -8.15)
    open(true)
    walk(7.1, -12.98)
    walk(5.31, -12.98)
    walk(5.31, -15.91)
    walk(8.43, -15.91)
    solid(7.3, -14.38)
    walk(5.31, -15.91)
    walk(5.31, -13.23)
    walk(1.59, -13.23)
    walk(1.59, -15.4)
    solid(-.31, -15.26)
    walk(1.59, -12)
    walk(0, -12)
    walk(0, 0)
    walk(-20.62, 0)
    walk(-20.62, -23.6)
    solid(-17.68, -8.99)
    solid(-16, -3.64)
end

function routes.farbenrain(walk, open, solid)
    walk(-4.67, 0)
    walk(-4.67, -3.46)
    solid(-4.67, -4.91)
    walk(0, -3.46)
    walk(0, -25)
    solid(2.62, -14.62)
    walk(0, -12.32)
    walk(0, -.77)
    for i = 0, 6 do
        local x = 7.05 + i*2.85
        walk(x+1.425, -.77)
        walk(x+1.425, -22.33)
        walk(x+1.425, -.77)
        solid(x, -8.9)
    end
    walk(25.575, -12.32)
    walk(5.52, -12.32)
end

function routes.luettentanz(walk, open, solid)
    walk(-4.7, -5.7)
    walk(4.7, -14.13)
    walk(-1, -14.13)
    walk(-1, -19.76)
    walk(.65, -19.76)
    solid(0, -22.49)
    walk(-1, -19.76)
    walk(-1, -13.37)
    walk(-8.57, -13.37)
    walk(-8.57, -.52)
    walk(-14, -.52)
    for i = 1, 3 do
        local z = 2.48 - i*6.79
        walk(-14, z)
        walk(-11.82, z)
        solid(-10.64, z)
        walk(-14, z)
    end
end

function routes.klinkensiel(walk, open, solid)
    walk(3, 0)
    walk(3, -5.15)
    open(true)
    walk(3, -14.97)
    solid(.31, -10.302)
    walk(-10, -14.97)
    for _, x in ipairs({-11.35, -10, -8.65}) do
        walk(x, -15.16)
        walk(x, -33.2)
        walk(x, -15.16)
    end
    solid(-12.04, -24)
    solid(-8, -24)
    solid(-5, -24)
    solid(-15, -24)
end

-- Sweep the player's actual collision circle from the nearest lane through each activity.
return function(world, target, player)
    local c, s = math.cos(target.yaw), math.sin(target.yaw)
    local function point(x, z)
        return target.x + c*x - s*z, target.z + s*x + c*z
    end
    local function walk(x, z)
        local u, v = point(x, z)
        world:move(player, u-player.x, v-player.z, Game.radius)
        assert(math.abs(player.x-u)+math.abs(player.z-v) < .001,
            ("%s blocked before %.2f, %.2f at %.2f, %.2f"):format(target.id, x, z, player.x, player.z))
    end
    local function solid(x, z)
        local u, v = point(x, z)
        assert(world:blocked(u, v, .12), ("%s missing collision at %.2f, %.2f"):format(target.id, x, z))
    end
    local function open(automatic)
        local verb, door = Game.interaction(world, player, {player})
        assert(verb == "open" and door.automatic == automatic, target.id)
        for step = -2, 2 do
            local _, biome = Terrain.sample(door.x+step*door.sin, door.z+step*door.cos)
            assert(biome == "town", target.id .. " threshold")
        end
        assert(world:blocked(door.x, door.z, Game.radius))
        if automatic then
            player.move = {x = -door.sin, z = -door.cos}
        else
            assert(Game.action(world, player, {player}, "use"))
        end
        Game.updateDoors(world, {player}, 1, Game.radius)
        player.move = nil
        assert(world.open[door.id] and not world:blocked(door.x, door.z, Game.radius))
    end
    local distance = 0
    repeat
        player.x, player.z = point(0, distance)
        local _, biome = Terrain.sample(player.x, player.z)
        assert(biome == "town" and distance < 30, "Gap at " .. target.id)
        distance = distance + .25
    until Lanes.nearest(player.x, player.z) <= 0
    walk(0, 0)
    routes[target.id](walk, open, solid)
end
