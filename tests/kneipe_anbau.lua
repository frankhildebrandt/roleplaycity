-- Walk through the hall, use both rooms and check the same doors from inside.
local Game = require("games.linden")
local Scenery = require("games.linden.scenery")

return function(world, point, visitor, walk)
    local players = {visitor}
    local function eye(x, z, h)
        local u, v = point(x, z)
        return {x = u, y = world:height(u, v) + h, z = v}
    end
    local function at(item, x, z)
        local u, v = point(x, z)
        return math.abs(item.x - u) + math.abs(item.z - v) < 0.0001
    end
    local function seat(x, z, forwardZ)
        local before = {x = visitor.x, z = visitor.z}
        assert(Game.interaction(world, visitor, players) == "sit")
        assert(Game.action(world, visitor, players, "use") and visitor.state.sitting)
        assert(at(visitor, x, z))
        local look = eye(x, z + forwardZ, 1.35)
        local forward = (visitor.x - look.x) * math.sin(visitor.yaw) + (visitor.z - look.z) * math.cos(visitor.yaw)
        assert(math.abs(forward - 1) < 0.0001)
        local other = Game.spawn(2, "Ole")
        other.x, other.z = before.x, before.z
        assert(not Game.action(world, other, players, "use"))
        assert(Game.action(world, visitor, players, "use") and not visitor.state.sitting)
        assert(visitor.x == before.x and visitor.z == before.z)
    end
    local function privacy()
        for i = 0, 20 do
            local from = eye(-7.35 + i * 0.5, -10.54, 1.64)
            assert(world:trace(from, eye(-2.721, -13.711, 1.35)) < 1, "Exposed WC seat")
        end
    end

    local function pass(x, destination)
        local verb, door = Game.interaction(world, visitor, players)
        assert(verb == "open" and at(door, x, -11.45))
        assert(world:blocked(door.x, door.z, Game.radius))
        local from, to = eye(x, -10.54, 1.64), eye(x, -12.2, 1.64)
        assert(world:trace(from, to) < 1)
        assert(Game.action(world, visitor, players, "use") and world.open[door.id])
        Scenery.update(world)
        assert(at(door.object, x + 1.29, -11.45))
        assert(world:trace(from, to) == 1)
        assert(world:trace(eye(x, -10.54, 2.52), eye(x, -12.2, 2.52)) < 1)
        for _, other in ipairs(world.objects.slidingDoors) do
            if other ~= door then assert(not world.open[other.id]) end
        end
        privacy()
        walk(visitor, x, -11.45)
        assert(not Game.action(world, visitor, players, "use") and world.open[door.id])
        walk(visitor, x, destination)
        assert(Game.action(world, visitor, players, "use") and not world.open[door.id])
        Scenery.update(world)
        assert(at(door.object, x, -11.45))
    end

    assert(world:trace(eye(-7.3, -10.54, 2.52), eye(-4.48, -10.54, 2.52)) < 1)
    walk(visitor, -7.35, -10.54)
    walk(visitor, -4.84, -10.54)
    pass(-4.84, -12.2)
    walk(visitor, -4.84, -13.21)
    walk(visitor, -3.48, -13.21)
    walk(visitor, -3.48, -12.82)
    walk(visitor, -2.721, -12.82)
    seat(-2.721, -13.711, 1)
    walk(visitor, -3.48, -12.82)
    walk(visitor, -3.48, -13.21)
    walk(visitor, -4.84, -13.21)
    walk(visitor, -4.84, -12.2)
    pass(-4.84, -10.54)
    walk(visitor, -0.82, -10.54)
    pass(-0.82, -12.2)
    walk(visitor, -0.82, -12.764)
    walk(visitor, 0.56, -12.764)
    seat(1.404, -12.8365, -1)
    walk(visitor, -0.82, -12.764)
    walk(visitor, -0.82, -12.2)
    pass(-0.82, -10.54)
    walk(visitor, -4.48, -10.54)
end
