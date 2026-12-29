local Game = require("games.linden")
local Plan = require("games.linden.places.asphalt.plan")
local Pace = require("tests.pace")
local Collision = require("games.linden.vehicles.collision")
local Chassis = require("games.linden.vehicles.chassis")
local Lanes = require("games.linden.island.lanes")
local routes = {}

function routes.gleishaken(walk, solid)
    walk({0, 5.57, .17}, {0, 5.91, .34}, {0, 6.24, .51}, {0, 10, .68}, {-2.6, 12.63, .68},
        {2.6, 12.63, .68}, {0, 10}, {0, 4.81, 0}, {-4.64, 4.81}, {-4.64, 16.4}, {-1.81, 16.4},
        {-1.81, 17.42}, {2.04, 17.42}, {4.59, 15.18}, {4.59, 2.4})
    solid({3.34, 10}, {0, 13.34}, {1.86, 6.66}, {5.49, 16.41}, {0, 15.58}, {0, 19})
end

function routes.betonbucht(walk, solid)
    walk({0, 2}, {-6.82, 2}, {-6.82, 9.5}, {-12.1, 9.5, .525}, {-14.95, 9.5, 2.1},
        {0, 9.5, .78}, {14.95, 9.5, 2.1}, {6.79, 9.5, 0}, {6.79, 14.5}, {0, 15.5},
        {0, 16.18, .16}, {0, 17, .32}, {0, 19, .64}, {0, 20.62, .96}, {-6.12, 20.62, .96},
        {-6.12, 14.45, 0})
    solid({15.62, 9.5}, {-15.62, 9.5}, {3, 21.44}, {0, 21.91}, {5.2, 4}, {0, 10.79})
end

-- Start on the paved drive and fan out into all three bays, keeping all four corners off the grass.
local function driving(world, site)
    local probe = {spec = Chassis}
    local function blocked(x, d, yaw)
        probe.x, probe.z = Plan.point(site, x, d)
        probe.yaw = yaw or 0
        local y = world:height(probe.x, probe.z)
        return Collision.blocked(world.vehicles, probe, probe.x, y, probe.z, probe.yaw)
    end
    for _, bay in ipairs({0, -7.875, -11.325, -14.775}) do
        local start = math.max(bay, -7.875)
        for d = -site.road-site.setback, bay == 0 and 17 or 11.7, .125 do
            local t = math.max(0, math.min(1, (d+5)/13))
            local x = start + (bay-start)*t*t*(3-2*t)
            local yaw = math.atan((start-bay)*6*t*(1-t)/13)
            assert(not blocked(x, d, yaw), ("Car lane blocked at %.2f / %.2f"):format(x, d))
            for a = -1, 1, 2 do
                for b = -1, 1, 2 do
                    local u, v = Chassis.point(probe, a*Chassis.halfWidth, b*Chassis.halfLength)
                    assert(Lanes.nearest(u, v) <= 0 or select(2, world.terrain.sample(u, v)) == "town",
                        ("Unpaved drive at %.2f / %.2f"):format(u, v))
                end
            end
        end
    end
    for i = 0, 31 do assert(not blocked(0, 16.9, i*math.pi/16)) end
    assert(blocked(0, 21.7) and blocked(10, 9) and blocked(-7.875, 13))
end

function routes.tiefgang(walk, solid, use, world, site)
    walk({0, 16.9, 0}, {0, 2}, {10, 2}, {10, 10.12, -.18}, {10, 11.41, -.9},
        {10, 18.42, -1.44}, {10, 9.32, 0}, {12.64, 9.32}, {12.64, 19.78},
        {6.01, 19.78}, {6.01, 14.81}, {0, 14.81})
    solid({9.18, 15.42}, {10.81, 15.42}, {10, 19.1}, {13.72, 16.57}, {0, 23.3}, {-7.88, 14.51})
    local x, z = Plan.point(site, 10, 14)
    assert(world.terrain.sample(x, z) < world:height(x, z)-.1)
    driving(world, site)
end

function routes.spruehwerft(walk, solid)
    walk({0, 16.74, 0}, {-6.91, 16.74}, {-8.79, 11.81}, {0, 11.81}, {0, 2.61},
        {10, 2.61}, {10, 4.57, .18}, {10, 6.33, 1.08}, {10, 16.26, 1.8}, {10, 3.2, 0})
    solid({0, 18.71}, {11.55, 9.16}, {9.02, 12.12}, {10, 16.96}, {-10.71, 11.74}, {-9.71, 1.99})
end

function routes.reststrom(walk, solid, use, world, site)
    local function doorway(clear)
        local x, z = Plan.point(site, 4.95, 12.8)
        assert(world:blocked(x, z, Game.radius) ~= clear)
    end
    solid({0, .15}, {-7.64, 12}, {0, 17.21}, {0, 12.8}, {2.7, 8.61}, {-4.54, 4.12}, {4.95, 12.8})
    walk({0, -2}, {0, 2}, {-5.6, 2}, {-5.6, 6.64}, {-5.6, 7.63}, {0, 7.63},
        {0, 8.09, .17}, {0, 8.41, .34}, {0, 9.78, .51}, {-1.51, 10.43, .51}, {0, 9.78},
        {0, 7.42, 0}, {4.95, 7.42}, {4.95, 12.05})
    local door = use("open")
    assert(door.object.shape.id == "speicher_tuer")
    doorway(true)
    walk({4.95, 13.54})
    assert(use("close") == door)
    doorway(false)
    walk({4.95, 14.12}, {.46, 14.12}, {-5.77, 14.12}, {4.95, 14.12}, {4.95, 13.54})
    assert(use("open") == door)
    walk({4.95, 12.05})
    assert(use("close") == door)
    walk({4.95, 7.31}, {0, 7.31}, {0, -2.13})
    doorway(false)
end

-- Drive the same steering, gravity and door control as a player at 60 Hz.
return function(world, site, player)
    local id = site.target.id
    local players = {player}
    local base = world:height(site.x, site.z)
    local function use(verb)
        local action, item = Game.interaction(world, player, players)
        assert(action == verb and Game.action(world, player, players, "use"), verb)
        Game.updateDoors(world, players, .5, Game.radius)
        return item
    end
    local function solid(...)
        for _, p in ipairs({...}) do
            local x, z = Plan.point(site, p[1], p[2])
            assert(world:blocked(x, z, .16), ("%s gap at %.2f / %.2f"):format(id, p[1], p[2]))
        end
    end
    local function walk(...)
        for _, goal in ipairs({...}) do
            local x, z = Plan.point(site, goal[1], goal[2])
            local dx, dz = x-player.x, z-player.z
            local length = math.sqrt(dx*dx+dz*dz)
            player.move = {x = dx/length, z = dz/length}
            for _ = 1, Pace.ticks(dx, dz) do
                if id == "reststrom" then Game.updateDoors(world, players, 1/60, Game.radius) end
                Game.step(world, player, player.move, 1/60)
                assert(not player.state.lift and not player.state.ragdoll, id .. " fall")
                if (x-player.x)^2+(z-player.z)^2 < .025^2 then break end
            end
            player.move = nil
            assert((x-player.x)^2+(z-player.z)^2 < .025^2,
                ("%s blocked before %.2f / %.2f at %.3f, %.3f"):format(id, goal[1], goal[2], player.x, player.z))
            if goal[3] then assert(math.abs(world:height(player.x, player.z)-base-goal[3]) < .02, id) end
        end
    end
    walk({0, -site.setback-site.road}, {0, -site.setback})
    routes[id](walk, solid, use, world, site)
end
