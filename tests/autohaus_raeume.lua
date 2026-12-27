local Game = require("games.linden")
local Scenery = require("games.linden.scenery")

-- Reach each room from the street, close the door behind the visitor and leave again.
return function(world, point, walk, sit)
    local function blocked(x, z)
        local p = point(x, z)
        return world:blocked(p.x, p.z, Game.radius)
    end

    local function use(player, verb)
        local players = {player}
        local action, box = Game.interaction(world, player, players)
        assert(action == verb and Game.action(world, player, players, "use"))
        Scenery.update(world)
        return box
    end

    local function room(x, path, inside)
        local outside = walk(path)
        local player, guest = Game.spawn(1, "Mira"), Game.spawn(2, "Frank")
        player.x, player.z = outside.x, outside.z
        local a, b = point(x, -15.1, 1.6), point(x, -16.9, 1.6)
        assert(blocked(x, -16) and world:trace(a, b) < 1)
        local door = use(player, "open")
        assert(door.object.shape.id == "autohaus_schiebetuer")
        assert(not blocked(x, -16) and blocked(-x, -16) and world:trace(a, b) == 1)
        assert(world:trace(point(x, -15, 2.08), point(x, -17, 2.08)) == 1)
        assert(world:trace(point(x, -15, 2.6), point(x, -17, 2.6)) < 1)
        assert((door.object.x - door.x)^2 + (door.object.z - door.z)^2 > door.w^2)
        guest.x, guest.z = door.x, door.z
        assert(not Game.action(world, player, {player, guest}, "use"), "Closed through another player")
        assert(not blocked(x - 0.35, -16) and not blocked(x + 0.35, -16))
        for _, u in ipairs({x - 0.23, x, x + 0.23}) do
            walk({{u, -15.1}, {u, -16.9}})
        end
        player.x, player.z = b.x, b.z
        assert(door == use(player, "close") and blocked(x, -16))
        assert(door.object.x == door.x and door.object.z == door.z)
        inside()
        assert(door == use(player, "open"))
        walk({{x, -16.9}, {x, -15.1}})
        player.x, player.z = a.x, a.z
        assert(door == use(player, "close") and not world.open[door.id])
    end

    room(-4.8, {{0, 4}, {0, -9.83}, {-4.8, -9.83}, {-4.8, -15.1}}, function()
        sit(-3.24, -18.64, 90, {{-4.8, -16.9}, {-4.8, -18.64}, {-4.18, -18.64}})
        sit(-1.18, -18.64, -90, {{-4.8, -16.9}, {-0.21, -16.9}, {-0.21, -18.64}})
    end)
    room(4.8, {{0, 4}, {0, -9.83}, {3, -9.83}, {3, -13.27}, {4.8, -13.27}, {4.8, -15.1}}, function()
        sit(5.79, -20.16, 0, {{4.8, -16.9}, {4.8, -19.18}, {5.79, -19.18}}, 0.116)
        walk({{5.79, -19.18}, {3.24, -19.18}, {3.24, -18}, {4.8, -18}, {4.8, -16.9}})
    end)
    for _, xy in ipairs({{-6.68, -17}, {6.68, -18}, {1.7, -18}, {-2.2, -18.64}, {-5.04, -20.72},
                         {3.24, -20.29}, {5.79, -20.16}, {4.8, -20.72}}) do
        assert(blocked(unpack(xy)), "Missing wall or fixture")
    end
    assert(world:trace(point(-5.04, -19, 1.6), point(-5.04, -21.4, 1.6)) == 1)
    assert(world:trace(point(4.8, -19, 2.55), point(4.8, -21.4, 2.55)) < 1)
    assert(world:trace(point(0, -18, 1.6), point(3, -18, 1.6)) < 1)
end
