local Game = require("games.linden")
local Levels = require("games.linden.levels")
local Plan = require("games.linden.walkways.plan")
local Style = require("games.linden.client")
local Simulation = require("engine.simulation")
local Protocol = require("engine.protocol")
local Actors = require("engine.client.actors")
local client = require("engine.world").new(Game.layout)
local abs = math.abs

-- Follow a real arrival through the courtyard to the street and back. A bystander receives
-- full and delta snapshots at 20 Hz and interpolates the traveller at 60 Hz.
-- Measure height above the ground so kerbs on the approach do not count as changes of floor.
local function route(site)
    local sim, actors = Simulation.new(Game), Actors.new(Style.snap)
    local p = assert(sim:join(1, "Nora"))
    local stop = site.timber and "west" or "sued"
    assert(sim:action(p, "travel:" .. stop))
    local startX, startZ = p.x, p.z
    local entry = site.timber and -683 or 3560
    local observer = assert(sim:join(2, "Emil"))
    observer.x, observer.z = Plan.point(site, -5, -site.deck/2)
    assert(not sim.world:blocked(observer.x, observer.z, Game.radius))
    local packet, base
    local previous, last = 0, 0
    local function step(move)
        sim:input(p, move)
        sim:step()
        local y = sim.world.groundHeight(p, p.x, p.z)
        local rise = y - sim.world:height(p.x, p.z)
        assert(not p.state.ragdoll and abs(rise - previous) < 0.075, "Discontinuous floor")
        previous = rise
        if not packet or sim.tick%3 == 0 then
            local data
            if sim.tick%90 == 0 then base = nil end
            data, base = Protocol.snapshot(sim, observer, nil, base)
            packet = assert(Protocol.readSnapshot(data, Game, packet and {[packet.tick] = packet}))
            local q = assert(packet.players[p.id])
            assert(q.state.look == p.state.look and q.state.climb == p.state.climb and q.state.floor == p.state.floor)
            assert(abs(sim.world.groundHeight(q, q.x, q.z) - y) < 0.006, "Wrong remote height")
            if p.state.climb then assert(abs(q.state.grip - p.state.grip) <= 0.0051) end
        end
        actors:update(packet.players, sim.dt, packet.tick)
        local q = actors.visible[p.id]
        local shown = Levels.view(client, q.state.floor):height(q.x, q.z) + q.lift - client:height(q.x, q.z)
        assert(abs(shown - last) < 0.09, "Rendered height jumped at layer change")
        last = shown
        if p.state.floor == Plan.level and y > 0 then
            local from, to = {x = p.x, z = p.z, y = y+0.5}, {x = p.x, z = p.z, y = y-0.5}
            assert(abs(sim.world:trace(from, to) - 0.5) < 0.09, "Missing tread or landing")
        end
        if p.state.climb or p.state.floor == Plan.level then assert(Game.location(sim.world, p) == site.name) end
    end

    local function walk(x, z, floor)
        for _ = 1, 1500 do
            local dx, dz = x - p.x, z - p.z
            local distance = math.sqrt(dx*dx + dz*dz)
            if distance < 1e-5 then
                assert(p.state.floor == floor and not p.state.lift)
                return
            end
            local divisor = math.max(distance, 5.8*sim.dt)
            step({x = dx/divisor, z = dz/divisor, run = true})
            assert(p.speed > 0, ("Blocked near %.2f / %.2f"):format(p.x, p.z))
        end
        error("Approach took too long")
    end

    local function localWalk(u, v, floor)
        local x, z = Plan.point(site, u, v)
        walk(x, z, floor)
    end

    local function ladder(direction, floor)
        local verb, target = Game.interaction(sim.world, p, sim.players)
        assert(verb == "ladder" and target == site and sim:action(p, "use"))
        for _ = 1, 720 do
            step({x = 0, z = -direction, run = true})
            if not p.state.climb then
                assert(not p.state.lift and not p.state.grip and not p.move and not p.transfer)
                assert(p.state.floor == floor and not Levels.view(sim.world, floor):blocked(p.x, p.z, Game.radius))
                return
            end
        end
        error("No safe exit")
    end

    walk(site.x, entry, 0)
    localWalk(0, -site.length - 1.6, 0)
    localWalk(0, -site.length + site.run + Plan.landing/2, Plan.level)
    assert(abs(last - site.height/2) < 0.01)
    localWalk(0, -0.96, Plan.level)
    ladder(-1, 0)
    localWalk(0, 2.4, 0)
    local x, z = Plan.point(site, site.timber and 20.9 or 10, 2.4)
    walk(x, z, 0)
    walk(x, site.timber and -700 or 3470, 0)
    sim.world.grid:prune({}, 0)
    walk(x, z, 0)
    localWalk(0, 2.4, 0)
    localWalk(0, 1.18, 0)
    ladder(1, Plan.level)
    localWalk(0, -site.length - 1.6, 0)
    walk(site.x, entry, 0)
    walk(startX, startZ, 0)
end

assert(#Plan.sites >= 2)
for _, site in ipairs(Plan.sites) do route(site) end
require("tests.stege_sites")
require("tests.stege_ladder")
require("tests.stege_client")
require("tests.stege_pose")
require("tests.stege_steps")
require("tests.stege_wear")
