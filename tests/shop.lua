-- Run from the project root with LuaJIT. Uses the same game actions and collision grid as the server.
package.path = "./?.lua;./?/init.lua;" .. package.path
local Objects = require("engine.world.objects")
local World = require("engine.world")
local Linden = require("games.linden")
local original = Linden.layout.objects
local originalCount = #original.all
local Game = require("games.shop")
local build = require("games.linden.placements.shop")
local radius = Game.radius

local function close(a, b)
    assert(math.abs(a - b) < 0.0001, ("%g does not match %g"):format(a, b))
end

local function frame(origin)
    local angle = math.rad(origin.yaw)
    return function(x, z)
        return origin.x + x * math.cos(angle) + z * math.sin(angle),
               origin.z - x * math.sin(angle) + z * math.cos(angle)
    end
end

local function paths(world, point)
    local function blocked(x, z)
        local px, pz = point(x, z)
        return world:blocked(px, pz, radius)
    end
    for _, sign in ipairs({-1, 1}) do
        assert(not blocked(sign * 0.76, 0) and blocked(sign * 0.8, 0))
        assert(not blocked(sign * 0.56, -10) and blocked(sign * 0.60, -10))
        assert(blocked(sign * 2.9, 0) and blocked(sign * 5.7, -5))
        assert(blocked(sign * 1.99, -4.3) and blocked(sign * 2.31, -9.45))
    end
    assert(blocked(3.28, -2.12) and blocked(-3.515, -1.125))
    local walker = {}
    walker.x, walker.z = point(0, 3)
    for _, target in ipairs({
        {0, -11.8}, {0, -8.14}, {-4.1, -8.14}, {-4.1, -2.5}, {0, -2.5},
        {0, -1}, {4.96, -1}, {4.96, -8.14}, {0, -8.14}, {0, -3.1}, {3, -3.1},
        {0, -3.1}, {0, 3},
    }) do
        local x, z = point(target[1], target[2])
        world:move(walker, x - walker.x, z - walker.z, radius)
        close(walker.x, x)
        close(walker.z, z)
    end
    local function ray(x, y, z)
        local px, pz = point(x, z)
        return {x = px, y = world:height(px, pz) + y, z = pz}
    end
    assert(world:trace(ray(0, 1.7, 2), ray(0, 1.7, -12)) == 1)
    assert(world:trace(ray(0, 2.9, 1), ray(0, 2.9, -1)) < 1)
    assert(world:trace(ray(0, 2.6, -9), ray(0, 2.6, -11)) < 1)
    assert(world:trace(ray(-3, 1.6, 1), ray(-3, 1.6, -1)) < 1)
    assert(world:trace(ray(0, 1.5, -4), ray(0, 5, -4)) < 1)
end

local function seat(world, point, x, z, sx, sz, yaw)
    local a, b = Game.spawn(1, "Anne"), Game.spawn(2, "Ben")
    local players = {a, b}
    a.x, a.z = point(x, z)
    b.x, b.z = a.x, a.z
    assert(not world:blocked(a.x, a.z, radius))
    local targetX, targetZ = point(sx, sz)
    assert(Game.action(world, a, players, "use") and a.state.sitting)
    close(a.x, targetX)
    close(a.z, targetZ)
    close(math.cos(a.yaw - math.rad(yaw)), 1)
    local seatedX, seatedZ = a.x, a.z
    Game.step(world, a, {x = 1, z = 0, run = true}, 1)
    assert(a.speed == 0 and a.x == seatedX and a.z == seatedZ)
    local _, other = Game.interaction(world, b, players)
    assert(not other or other.x ~= a.x or other.z ~= a.z)
    assert(Game.action(world, a, players, "use") and not a.state.sitting)
    assert(b.x == a.x and b.z == a.z and not world:blocked(a.x, a.z, radius))
    assert(Game.action(world, b, players, "use") and b.state.sitting)
    close(b.x, targetX)
    close(b.z, targetZ)
end

require("tests.shop_stock")(Game.layout.objects)
local demo = World.new(Game.layout)
for id = 1, Game.capacity do
    local actor = Game.spawn(id, "Person" .. id)
    assert(not demo:blocked(actor.x, actor.z, radius), "Spawn obstructed for player " .. id)
end
local front = frame(Game.entrance)
paths(demo, front)
seat(demo, front, 3, -3.1, 3.85, -3.28, 180)
for _, x in ipairs({2.52, 3.64}) do seat(demo, front, x, 2.1, x, 1.1125, 180) end
assert(Linden.layout.objects == original and #original.all == originalCount, "The default island was modified")
assert(Game.layout.objects ~= original and Game.layout.objects.library ~= original.library)

local copies = Objects.new(48, function() return 2 end)
local first, second = {x = 0, z = 0, yaw = 0}, {x = 24, z = 24, yaw = 37}
local lights = build(copies, first)
local count = #copies.all
local rotated = build(copies, second)
assert(#copies.all == 2 * count and #lights == 8 and #rotated == #lights)
local project = World.new({
    size = 48, extent = 4, objects = copies, clearance = Game.layout.clearance,
    terrain = {height = copies.height, blocked = function() return false end},
    generate = function(cell)
        cell.seats = {}
        copies:populate(cell)
    end,
})
local transform = frame(second)
for i = 1, count do
    local a, b = copies.all[i], copies.all[count + i]
    local x, z = transform(a.x, a.z)
    assert(a.shape == b.shape and a.shape.levels and #a.shape.levels == 3)
    close(b.x, x)
    close(b.z, z)
    close(b.y, a.y)
    close(b.yaw - a.yaw, math.rad(second.yaw))
end
for i, light in ipairs(lights) do
    local x, z = transform(light.x, light.z)
    close(rotated[i].x, x)
    close(rotated[i].z, z)
    close(rotated[i].y, light.y)
end
paths(project, transform)
seat(project, transform, 3, -3.1, 3.85, -3.28, second.yaw + 180)
print(("PASS shop • %d instances per shop, two entrances, aisles, seating, rotated reuse"):format(count))
