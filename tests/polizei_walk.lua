-- Reachability from outside with the actual movement and interaction rules.
local Game = require("games.linden")
local Pace = require("tests.pace")
local Walk = {}
local radius, step = Game.radius, 0.16

local function point(site, x, z)
    return site.x + site.c*x + site.s*z, site.z - site.s*x + site.c*z
end

-- Follow a straight game-space path and require arrival without sliding around furniture.
function Walk.to(world, site, player, x, z)
    local u, v = point(site, x, z)
    world:move(player, u - player.x, v - player.z, radius)
    assert(math.abs(player.x-u) + math.abs(player.z-v) < .001,
           ("Route blocked before %.2f / %.2f"):format(x, z))
end

function Walk.threshold(site, item, entrance)
    local dx, dz = item.x - site.x, item.z - site.z
    assert(math.abs(dx*site.c - dz*site.s - entrance) < 1e-5, item.shape.id .. " off centre")
end

function Walk.approach(world, site, entrance)
    local visitor = require("games.polizei").spawn(1, "Nora")
    local x, z = point(site, entrance, 2.5)
    world:move(visitor, x - visitor.x, 0, radius)
    world:move(visitor, 0, z - visitor.z, radius)
    assert(math.abs(visitor.x-x) + math.abs(visitor.z-z) < 1e-5, "Approach blocked")
end

function Walk.perimeter(world, site, plan)
    local function blocked(x, z)
        local a, b = point(site, x, z)
        assert(world:blocked(a, b, 0.02), "Gap in " .. plan.shell)
    end
    for x = -plan.half, plan.half, .18 do
        if not plan.door or math.abs(x - plan.door[1]) > plan.door[3]/2 then blocked(x, 0) end
        if not plan.back or math.abs(x - plan.back[1]) > plan.back[3]/2 then blocked(x, -plan.depth) end
    end
    for z = .12, plan.depth, .18 do
        blocked(-plan.half + .12, -z)
        blocked(plan.half - .12, -z)
    end
end

function Walk.reception(game)
    local sim = require("engine.simulation").new(game)
    local guests = {sim:join(1, "Nora"), sim:join(2, "Emil")}
    local function walk(z)
        for _ = 1, math.ceil(13 / (Pace.walk * sim.dt)) do
            for _, guest in ipairs(guests) do sim:input(guest, {x = 0, z = z}) end
            sim:step()
        end
    end
    walk(-1)
    for _, guest in ipairs(guests) do
        local distance = guest.z - (game.sites.stadt.z - 3.64)
        assert(distance >= .42 + radius - 1e-5 and distance < .42 + radius + .06)
        assert(guest.speed == 0, "Failed to stop at the public counter")
    end
    walk(1)
    for _, guest in ipairs(guests) do assert(guest.z > game.sites.stadt.z + 9) end
end

function Walk.door(world, site, x, z, width, height)
    local p, length = {}, 1.08
    p.x, p.z = point(site, x, z + length)
    local function trace(offset, level)
        local a, b = point(site, x + offset, z + length)
        local c, d = point(site, x + offset, z - length)
        local y = world:height(a, b) + level
        return world:trace({x = a, y = y, z = b}, {x = c, y = y, z = d})
    end
    assert(trace(0, 2.08) == 1 and trace(0, height + 0.05) < 1, "Missing or low lintel")
    for _, side in ipairs({-1, 1}) do
        assert(trace(side * (width/2 + 0.21), 1.61) < 1, "Open jamb")
        local u, v = point(site, x + side * (width/2 - radius - 0.04), z)
        assert(not world:blocked(u, v, radius), "Narrowed passage")
        world:move(p, side*site.s*2*length, side*site.c*2*length, radius)
        u, v = point(site, x, z + side * length)
        assert(math.abs(p.x-u) + math.abs(p.z-v) < 1e-5, "Door blocked")
    end
end

-- Flood from the approach on a 16 cm grid. A valid edge is one full World:move step.
function Walk.from(world, site, entrance, depth, upstairs)
    local x0, z0 = point(site, entrance, upstairs and -.92 or 2.5)
    assert(not world:blocked(x0, z0, radius))
    local queue, tried = {{i = 0, j = 0, x = x0, z = z0}}, {[0] = true}
    local function enter(i, j, prev)
        local key = i + 1024*j
        if tried[key] then return end
        tried[key] = true
        local x, z = x0 + i*step, z0 + j*step
        local dx, dz = x - site.x, z - site.z
        local u, v = dx*site.c - dz*site.s, dx*site.s + dz*site.c
        if upstairs and u < -4.32 and v < -1.65 and v > -5.93 then return end
        if u < -8.3 or u > (depth and 10.4 or 8.3) or v < -(depth or 11.5) or v > 2.6 then return end
        local p = {i = i, j = j, x = prev.x, z = prev.z}
        world:move(p, x - prev.x, z - prev.z, radius)
        if math.abs(p.x-x) + math.abs(p.z-z) < 1e-6 then queue[#queue+1] = p end
    end
    for _, p in ipairs(queue) do
        enter(p.i + 1, p.j, p)
        enter(p.i - 1, p.j, p)
        enter(p.i, p.j + 1, p)
        enter(p.i, p.j - 1, p)
    end
    return queue
end

function Walk.access(queue, item, offset)
    local x, z = point(item, 0, offset)
    for _, p in ipairs(queue) do
        if (p.x-x)^2 + (p.z-z)^2 < step^2 then return end
    end
    error(("No route to %s at %.2f / %.2f"):format(item.shape.id, x, z))
end

function Walk.seats(world, queue, expected, game, floor)
    game = game or Game
    local found, total = {}, 0
    local actor, guest = Game.spawn(1, "Nora"), Game.spawn(2, "Emil")
    actor.state.floor, guest.state.floor = floor, floor
    local players = {actor, guest}
    for _, p in ipairs(queue) do
        actor.x, actor.z = p.x, p.z
        local verb, seat = game.interaction(world, actor, players)
        if verb == "sit" and not found[seat] then
            found[seat], total = true, total + 1
            assert(game.action(world, actor, players, "use") and actor.state.sitting)
            Game.step(world, actor, {x = 0, z = 1, run = true}, 0.1)
            assert(actor.x == seat.x and actor.z == seat.z and actor.yaw == seat.yaw)
            guest.x, guest.z = p.x, p.z
            local _, other = game.interaction(world, guest, players)
            assert(other ~= seat, "Occupied seat offered twice")
            guest.x = guest.x + 2
            assert(game.action(world, actor, players, "use") and not actor.state.sitting)
            assert(actor.x == p.x and actor.z == p.z and not world:blocked(actor.x, actor.z, radius))
        end
    end
    assert(total == expected, ("Reached %d of %d seats"):format(total, expected))
end

return Walk
