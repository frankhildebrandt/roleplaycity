package.path = "./?.lua;./?/init.lua"
local Game = require("games.linden")
local Pace = require("tests.pace")
local Levels = require("games.linden.levels")
local Simulation = require("engine.simulation")
local Protocol = require("engine.protocol")
local World = require("engine.world")
local mesh = require("tests.lookout_mesh")
local buildings = require("games.linden.island.buildings")
local client = World.new(Game.layout)

local function height(world, p)
    return Levels.view(world, p.state.floor):height(p.x, p.z)
end

local function route(site, run)
    local sim = Simulation.new(Game)
    local p, world = sim:join(1, "Nora"), sim.world
    local step = (run and Pace.run or Pace.walk) * sim.dt
    local function point(x, z)
        return site.x + site.facing*x, site.z + site.facing*z
    end

    -- A vertical ray must meet a tread within half a riser of the continuous walking surface.
    local function contact(y)
        local from = {x = p.x, y = y + 0.5, z = p.z}
        local to = {x = p.x, y = y - 0.5, z = p.z}
        assert(math.abs(world:trace(from, to) - 0.5) < 0.11, "Missing tread or landing")
    end

    -- Check the client's height against the authoritative position, including floor changes.
    local function walk(x, z, floor, rise)
        local tx, tz = point(x, z)
        for _ = 1, Pace.ticks(tx-p.x, tz-p.z, run) do
            local dx, dz = tx - p.x, tz - p.z
            local distance = math.sqrt(dx*dx + dz*dz)
            if distance < 1e-5 then break end
            local divisor, before = math.max(distance, step), height(world, p)
            sim:input(p, {x = dx/divisor, z = dz/divisor, run = run})
            sim:step()
            local after = height(world, p)
            assert(p.speed > 0, ("Blocked at %.3f / %.3f on floor %d"):format(p.x, p.z, p.state.floor))
            assert(math.abs(after - before) <= step, "Height discontinuity")
            if p.state.floor > 0 and after > site.y then contact(after) end
            local snap = assert(Protocol.readSnapshot(Protocol.snapshot(sim, p), Game))
            local actor = snap.players[p.id]
            assert(actor.state.floor == p.state.floor and math.abs(height(client, actor) - after) < 0.001)
        end
        assert(math.abs(tx - p.x) + math.abs(tz - p.z) < 0.001 and p.state.floor == floor)
        assert(math.abs(height(world, p) - site.y - rise) < 0.001)
        assert(not Game.location(world, p):find("Stadtwache"))
    end

    -- Push a second walker into the barrier without moving the visitor off the tested route.
    local function rail(dx, dz, distance, width)
        local probe = Game.spawn(2, "Emil")
        probe.x, probe.z, probe.state.floor = p.x, p.z, p.state.floor
        local move = {x = dx*site.facing, z = dz*site.facing, run = true}
        probe.yaw, probe.speed = math.atan2(-move.x, -move.z), 5.8
        for _ = 1, 60 do Game.step(world, probe, move, sim.dt) end
        local moved = math.abs(probe.x - p.x) + math.abs(probe.z - p.z)
        assert(probe.speed == 0 and probe.state.floor == p.state.floor, "Walked through a guard")
        local gap = distance - Game.radius - (width or 0.1)/2 - moved
        assert(gap >= -0.001 and gap < 0.1, ("Misplaced guard by %.3f m"):format(gap))
    end

    assert(sim:action(p, "travel:gipfel"))
    walk(3.9, 5.6, 0, 0)
    walk(4.25, -4.5, 0, 0)
    walk(0.73, -4.5, 0, 0)
    local floors = {[0] = 0, 3, 1, 4, 2}
    local rise = site.h * 0.73 / 4
    for i = 1, 4 do
        local s = i % 2 == 1 and 1 or -1
        walk(s*0.73, -s*2.4, floors[i-1], (i-1)*rise)
        walk(s*0.73, 0, i < 3 and 3 or 4, (i-0.5)*rise)
        rail(-1, 0, 0.73)
        rail(1, 0, 0.73)
        walk(s*0.73, s*2.4, floors[i], i*rise)
        if i < 4 then rail(0, s, 0.6) end
    end

    local deck = 4*rise
    assert(Game.location(world, p):find("Ausguck"))
    walk(2.5, -2.4, 2, deck)
    rail(0, -1, 1.16)
    walk(2.5, 0, 2, deck)
    rail(1, 0, 1.06, 0.2)
    rail(-1, 0, 2.5)
    walk(2.5, 2.4, 2, deck)
    walk(-0.73, 2.4, 2, deck)
    rail(0, 1, 1.16)
    rail(0, -1, 0.6)
    walk(-2.5, 2.4, 2, deck)
    walk(-2.5, 0, 2, deck)
    rail(-1, 0, 1.06, 0.2)
    rail(1, 0, 1.04)
    walk(-2.5, -2.4, 2, deck)
    world.grid:prune({}, 0)
    for i = 4, 1, -1 do
        local s = i % 2 == 1 and 1 or -1
        walk(s*0.73, s*2.4, floors[i], i*rise)
        walk(s*0.73, 0, i < 3 and 3 or 4, (i-0.5)*rise)
        walk(s*0.73, -s*2.4, floors[i-1], (i-1)*rise)
    end
    walk(0.73, -4.5, 0, 0)
    walk(-0.73, -4.5, 0, 0)
    walk(-0.73, 1.5, 0, 0)
    walk(0.73, 1.5, 0, 0)
    walk(0.73, 4.5, 0, 0)

    local function trace(u)
        local x, z = point(u, 0)
        local y = site.y + deck
        return world:trace({x = x, y = y+1, z = z}, {x = x, y = y-1, z = z})
    end
    assert(trace(-0.73) == 1 and math.abs(trace(0.73) - 0.5) < 0.001, "Closed or missing deck")
    local x, z = point(3.2, 3.2)
    assert(world:blocked(x, z, Game.radius), "Missing foundation")
end

local count = 0
for _, site in ipairs(buildings) do
    if site.kind == "lookout" or site.kind == "barn" then mesh(site) end
    if site.kind == "lookout" then
        route(site, false)
        route(site, true)
        count = count + 1
    end
end
assert(count > 0, "Missing lookout")
