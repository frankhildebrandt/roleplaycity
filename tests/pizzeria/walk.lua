local Game = require("games.linden")
local Levels = require("games.linden.levels")
local Pace = require("tests.pace")
local Camera = require("engine.client.camera")

return function(world, player, target, point)
    local players = {player}
    local function height()
        return Levels.view(world, player.state.floor):height(player.x, player.z)
    end

    -- Exercise the same movement, collision and door poses as a network tick.
    local function go(x, depth, level, run)
        local p = point(x, depth)
        local dt = run and 1/20 or 1/60
        local stride = (run and Pace.run or Pace.walk)*dt
        for _ = 1, Pace.ticks(p.x-player.x, p.z-player.z, run) do
            local dx, dz = p.x-player.x, p.z-player.z
            local distance = math.sqrt(dx*dx + dz*dz)
            if distance < .00001 then break end
            local before, divisor = height(), math.max(distance, stride)
            player.move = {x = dx/divisor, z = dz/divisor, run = run}
            Game.updateDoors(world, players, dt, Game.radius)
            Game.step(world, player, player.move, dt)
            assert(math.abs(height() - before) <= stride*.61+.001, "Height discontinuity")
        end
        player.move = nil
        assert(math.abs(player.x-p.x)+math.abs(player.z-p.z) < .001,
            ("Blocked at %.3f / %.3f going to %.2f / %.2f"):format(
                player.z-target.origin.z, player.x-target.origin.x, x, depth))
        assert(player.state.floor == (level or 0) and not player.state.ragdoll, "Wrong storey")
    end

    local function use(verb)
        local actual, door = Game.interaction(world, player, players)
        assert(actual == verb and door.object.shape.id == "pizzeria_tuer", tostring(actual))
        assert(Game.action(world, player, players, "use"))
        return door
    end

    local function cross(x, depth, direction)
        local front, back = point(x, depth-.77), point(x, depth+.77)
        go(x, depth-.77*direction)
        assert(world:trace(front, back) < 1)
        local door = use("open")
        Game.updateDoors(world, players, .16, Game.radius)
        assert(world.doorState[door.id].phase > 0 and world.doorState[door.id].phase < 1)
        Game.updateDoors(world, players, .5, Game.radius)
        assert(world:trace(front, back) == 1)
        go(x, depth+.77*direction)
        assert(use("close") == door)
        Game.updateDoors(world, players, 1, Game.radius)
        assert(world:trace(front, back) < 1)
    end

    local function restore()
        local returning = Game.spawn(2, "Emil")
        assert(Game.profile.restore(world, returning, {}, Game.profile.encode(player), Game.radius))
        assert(returning.state.floor == player.state.floor and returning.x == player.x and returning.z == player.z)
    end

    local function flight(lane, run)
        go(lane, 7.82, 0, run)
        go(lane, 10.20, 3, run)
        assert(math.abs(height()+1.35) < .001 and Game.location(world, player) == target.name .. " · Treppe")
        restore()
        go(lane, 13.12, 1, run)
        go(-2.025, 13.12, 1, run)
        go(-2.025, 8.04, 1, run)
        assert(math.abs(height()+2.70) < .001 and Game.location(world, player) == target.name .. " · Weinkeller")
        restore()
        local camera = Camera.new()
        camera.yaw = -math.pi/2
        camera:place(world, {x = player.x, z = player.z, ground = height()})
        assert(not camera.inside and camera.eye.y < 0, "Surface blocked the cellar camera")
        go(-2.025, 13.12, 1, run)
        go(lane, 13.12, 1, run)
        go(lane, 10.20, 3, run)
        go(lane, 6.38, 0, run)
        assert(height() == 0 and Game.location(world, player) == target.name)
    end

    assert(Game.action(world, player, players, "travel:pizzeria"))
    go(0, -3)
    go(0, 4.18)
    Game.updateDoors(world, players, 3, Game.radius)
    assert(world:trace(point(0, -1), point(0, 1)) < 1)
    go(-5.19, 4.18)
    go(-5.19, 6.647)
    go(-7.95, 6.647)
    cross(-7.95, 7.30, 1)
    go(-7.95, 10.83)
    cross(-7.95, 7.30, -1)
    go(-5.19, 6.647)
    flight(-5.48, false)
    flight(-4.52, true)
    cross(-2.98, 7.30, 1)
    go(-2.98, 9.122)
    cross(-2.83, 11.80, 1)
    go(-2.83, 13.59)
    go(-7.69, 13.59)
    go(-2.83, 13.59)
    cross(-2.83, 11.80, -1)
    go(-2.85, 8.709)
    go(3.4, 8.709)
    cross(3.4, 11.80, 1)
    go(3.4, 13.876)
    go(1.41, 13.876)
    go(3.4, 13.876)
    cross(3.4, 11.80, -1)
    go(3.4, 9.518)
    go(7.071, 9.518)
    go(5.75, 9.518)
    cross(5.75, 11.80, 1)
    go(6.361, 13.643)
    cross(5.75, 11.80, -1)
    go(5.75, 8.98)
    go(-2.98, 8.98)
    cross(-2.98, 7.30, -1)
    go(-2.98, 4.53)
    go(0, 4.53)
    go(0, -target.distance)
end
