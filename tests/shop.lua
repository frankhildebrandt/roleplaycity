-- Run from the project root with LuaJIT. Uses the same game actions and collision grid as the server.
package.path = "./?.lua;./?/init.lua;" .. package.path
local Objects = require("engine.world.objects")
local World = require("engine.world")
local Placement = require("games.linden.workshop.placement")
local Linden = require("games.linden")
local original = Linden.layout.objects
local originalCount = #original.all
local Game = require("games.shop")
local build = require("games.linden.placements.shop")
local rooms = require("tests.shop_rooms")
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
        assert(not blocked(sign * 0.58, -14.73) and blocked(sign * 0.62, -14.73))
        assert(blocked(sign * 5.3, -13) and blocked(sign * 1.48, -13.6))
        assert(blocked(sign * 2.9, 0) and blocked(sign * 5.7, -5))
        assert(blocked(sign * 1.99, -4.3) and blocked(sign * 2.31, -9.45))
    end
    assert(blocked(3.28, -2.12) and blocked(-3.515, -1.125))
    assert(blocked(-3.55, -13.72) and blocked(4.90, -12.87) and blocked(2.37, -14.2))
    local walker = {}
    walker.x, walker.z = point(0, 3)
    for _, target in ipairs({
        {0, -16.3}, {0, -8.14}, {-4.1, -8.14}, {-4.1, -2.5}, {0, -2.5},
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
    assert(world:trace(ray(0, 1.7, 2), ray(0, 1.7, -16.3)) == 1)
    assert(world:trace(ray(0, 2.6, -14), ray(0, 2.6, -16)) < 1)
    assert(world:trace(ray(3, 1.6, -12), ray(3, 4, -12)) < 1)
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
    assert(Game.voice.gain(world, a, b) > 0 and Game.voice.gain(world, b, a) > 0)
    assert(Game.action(world, a, players, "use") and not a.state.sitting)
    assert((b.x - a.x)^2 + (b.z - a.z)^2 >= (2*radius)^2, "Standing up overlapped the next customer")
    assert(not world:blocked(a.x, a.z, radius))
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
rooms(demo, front, seat, 0)
seat(demo, front, 3, -3.1, 3.85, -3.28, 180)
for _, x in ipairs({2.52, 3.64}) do seat(demo, front, x, 2.1, x, 1.1125, 180) end
assert(Linden.layout.objects == original and #original.all == originalCount, "The default island was modified")
assert(Game.layout.objects ~= original and Game.layout.objects.library ~= original.library)
local town = World.new(Linden.layout)
local shop = require("games.linden.island.atlas").targets.shop.origin
paths(town, frame(shop))
rooms(town, frame(shop), seat, shop.yaw)
for _, site in ipairs(original.venues) do
    if site.target.origin == shop then
        for _, item in ipairs(original.all) do
            if math.abs(item.x - site.x) <= site.rx and math.abs(item.z - site.z) <= site.rz then
                local issue = Placement.check(town, item, item)
                assert(not issue, item.shape.id .. " " .. tostring(issue))
            end
        end
    end
end

local function flatWorld(objects)
    return World.new({
        size = 48, extent = 4, objects = objects, clearance = Game.layout.clearance,
        terrain = {height = objects.height, blocked = function() return false end},
        generate = function(cell)
            cell.seats, cell.shops = {}, {}
            objects:populate(cell)
        end,
    })
end

local bare = Objects.new(48, function() return 0 end)
bare:place("shop_anbau", {})
local shell = flatWorld(bare)
for _, sign in ipairs({-1, 1}) do
    assert(shell:blocked(3 * sign, 0, radius) and shell:blocked(3 * sign, -4.61, radius))
    assert(not shell:blocked(1.48 * sign, -1.84, radius))
end
assert(not shell:blocked(0, 0, radius) and not shell:blocked(0, -4.61, radius))

local copies = Objects.new(48, function() return 2 end)
local first, second = {x = 0, z = 0, yaw = 0}, {x = 24, z = 24, yaw = 37}
local lights = build(copies, first)
local count = #copies.all
local rotated = build(copies, second)
assert(#copies.all == 2 * count and #lights == 8 and #rotated == #lights)
local project = flatWorld(copies)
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
assert(#copies.slidingDoors == 4)
rooms(project, transform, seat, second.yaw)
seat(project, transform, 3, -3.1, 3.85, -3.28, second.yaw + 180)
print(("PASS shop • %d instances, entrances, aisles, office, WC, doors and seats in demo, town and rotated copy"):format(count))
