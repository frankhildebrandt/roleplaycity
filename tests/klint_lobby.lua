local Game = require("games.linden")
local Site = require("games.linden.klint.kcpd.site")
local Lift = require("games.linden.klint.kcpd.lift")

-- A van must clear both moving leaves, fit below the canopy and dismount in the bay.
local function delivery()
    local world = require("engine.world").new(Game.layout)
    local fleet = require("games.linden.vehicles").new(world)
    world.vehicles = fleet
    local p = Game.spawn(1, "Robin")
    local players = {p}
    local x, z = Site.x + 24.3, Site.z - 10
    local van = fleet:add(402, 7, {x = x, z = z}, math.pi)
    p.x, p.z = x + 1.6, z
    assert(fleet:use(p, players))
    for _ = 1, 900 do
        Game.updateDoors(world, players, 1/60, Game.radius)
        local move = van.z < Site.z + 20.5 and {forward = 1} or nil
        assert(fleet:step(p, move, 1/60))
        assert(van.damage == 0, "KCPD intake collision")
        if not move and van.speed == 0 then break end
    end
    assert(van.speed == 0 and math.abs(van.z - Site.z - 30) < 2)
    assert(fleet:use(p, players) and not p.state.car)
    assert(world:blocked(Site.x + 26, Site.z + 2, Game.radius), "KCPD gate did not close")
end

-- Walk through the actual moving leaves, including the public route and van intake.
return function(world)
    local p = Game.spawn(1, "Nora")
    local players = {p}
    local function walk(x, z)
        world:move(p, Site.x + x - p.x, Site.z + z - p.z, Game.radius)
        assert(math.abs(p.x - Site.x - x) + math.abs(p.z - Site.z - z) < 0.001,
            ("KCPD lobby blocked toward %.2f / %.2f at %.2f / %.2f"):format(x, z, p.x - Site.x, p.z - Site.z))
    end
    local function use(verb)
        local action, door = Game.interaction(world, p, players)
        assert(action == verb and door.floor == 0,
            ("KCPD expected %s at %.2f / %.2f, got %s"):format(verb, p.x - Site.x, p.z - Site.z, action))
        assert(Game.action(world, p, players, "use"))
        Game.updateDoors(world, players, 0.8, Game.radius)
        assert(world:blocked(door.x, door.z, Game.radius) == (verb == "close"))
        return door
    end
    local function cross(x, z, dx, dz)
        walk(x - dx, z - dz)
        local door = use("open")
        walk(x + dx, z + dz)
        assert(use("close") == door)
    end
    local function washroom(x, a, b)
        walk(x, 9.84)
        cross(x, 11, 0, 0.8)
        walk(x, 14.36)
        for _, u in ipairs({a, b}) do
            walk(u, 14.36)
            cross(u, 15.9, 0, 0.8)
            walk(u, 17.45)
            local verb, seat = Game.interaction(world, p, players)
            assert(verb == "sit" and seat.object.shape.id == "polizei_wc")
            assert(Game.action(world, p, players, "use") and p.state.sitting)
            assert(Game.action(world, p, players, "use") and not p.state.sitting)
            cross(u, 15.9, 0, -0.8)
            walk(u, 14.36)
        end
        walk(x, 14.36)
        cross(x, 11, 0, -0.8)
        walk(x, 9.84)
    end

    p.x, p.z, p.state.floor = Site.x, Site.z + 0.75, 0
    p.move = {x = 0, z = 1}
    Game.updateDoors(world, players, 0.4, Game.radius)
    p.move = nil
    walk(0, 5.84)
    walk(9, 5.84)
    walk(0, 5.84)
    walk(0, 9.84)
    washroom(-15, -16.5, -13.5)
    washroom(-9, -10.75, -8.25)
    walk(0, 9.84)
    walk(0, 22)
    assert(Lift.inside(p))
    walk(0, 16)
    cross(4, 16, 0.8, 0)
    cross(4, 16, -0.8, 0)
    walk(-4, 16)
    for _, z in ipairs({24, 31, 37}) do
        walk(-4, z)
        cross(-7, z, -0.8, 0)
        cross(-7, z, 0.8, 0)
        walk(-4, z)
    end
    walk(-4, 30)
    cross(4, 30, 0.8, 0)
    cross(18, 30, 0.8, 0)
    walk(24, 30)
    cross(18, 30, -0.8, 0)
    walk(11, 30)
    cross(11, 40, 0, 0.8)
    walk(11, 42)
    for x = -15, 15, 5 do
        walk(x, 42)
        cross(x, 44, 0, 0.8)
        walk(x, 47)
        cross(x, 44, 0, -0.8)
        walk(x, 42)
    end
    delivery()
end
