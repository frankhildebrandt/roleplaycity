local Game = require("games.linden")
local Plan = require("games.linden.walkways.plan")
local Levels = require("games.linden.levels")
local Ladder = require("games.linden.walkways.ladder")
local Simulation = require("engine.simulation")
local abs = math.abs

local function approach(site, above, store)
    local sim = Simulation.new(Game, store)
    local p = assert(sim:join(1, "Nora"))
    p.state.floor = above and Plan.level or 0
    p.x, p.z = Plan.point(site, 0.62, above and -1.32 or 1.44)
    sim:step()
    return sim, p
end

local function advance(sim, p, ticks, direction)
    local move = direction and {x = 0, z = -direction, run = true}
    for _ = 1, ticks do
        sim:input(p, move)
        sim:step()
    end
end

-- Reverse on the approach and halfway between two rungs. Dropping input must hold the last height.
local function interrupt(site, above)
    local sim, p = approach(site, above)
    local x, z, yaw, floor = p.x, p.z, p.yaw, p.state.floor
    assert(sim:action(p, "use"))
    advance(sim, p, 32)
    assert(p.transfer and sim:action(p, "use"))
    advance(sim, p, 35)
    assert(not p.state.climb and p.state.floor == floor and p.x == x and p.z == z and abs(p.yaw-yaw) < 1e-6)
    assert(sim:action(p, "use"))
    advance(sim, p, 180)
    assert(p.state.grip == 1 and not p.transfer and p.speed == 0)
    local direction = above and -1 or 1
    advance(sim, p, 86, direction)
    local height = p.state.lift
    advance(sim, p, 12, -direction)
    assert(abs((height-p.state.lift)*direction - 12*0.64*sim.dt) < 1e-6)
    sim:input(p, {x = 0, z = -direction})
    for _ = 1, 16 do sim:step() end
    height = p.state.lift
    for _ = 1, 30 do sim:step() end
    assert(p.state.lift == height and not p.move)
    for _, action in ipairs({"jump", "fall", "take", "rotate", "wave", "watch", "walk:2", "travel:missing"}) do
        assert(not sim:action(p, action) and p.state.lift == height)
    end
    assert(sim:action(p, "use") and p.release == -direction)
    advance(sim, p, 18)
    assert(sim:action(p, "use") and not p.release)
    height = p.state.lift
    advance(sim, p, 18)
    assert(p.state.lift == height and sim:action(p, "use"))
    advance(sim, p, 240)
    assert(not p.state.climb and p.state.floor == floor and not p.state.lift and not p.release)
end

-- A second player may wait at either end. Neither can occupy the same shaft or force an unsafe exit.
local function occupied(site, above)
    local sim, p = approach(site, above)
    local q = assert(sim:join(2, "Emil"))
    q.x, q.z = Plan.point(site, 0, above and 1.06 or -0.88)
    q.state.floor = above and 0 or Plan.level
    sim:step()
    assert(sim:action(p, "use") and not sim:action(q, "use"))
    local direction = above and -1 or 1
    advance(sim, p, 600, direction)
    local y = p.state.lift
    assert(y and p.state.grip == 1 and not p.transfer)
    assert(not sim.world.occupants:occupied(p, p.x, p.z, y))
    advance(sim, p, 16, -direction)
    assert((y - p.state.lift)*direction > 0.15)
    sim:leave(2)
    advance(sim, p, 330, direction)
    assert(not p.state.climb and p.state.floor == q.state.floor)
end

-- A late arrival at the exit must send the climber back along the same path, without overlap.
local function obstruct(site, above)
    local sim, p = approach(site, above)
    assert(sim:action(p, "use"))
    local direction = above and -1 or 1
    for _ = 1, 620 do
        advance(sim, p, 1, direction)
        if p.transfer and not p.transfer.enter then break end
    end
    assert(p.transfer and not p.transfer.enter)
    advance(sim, p, 8)
    local x, z = Plan.point(site, 0, Plan.anchor)
    local q = assert(sim:join(2, "Emil"))
    q.x, q.z = Plan.point(site, 0, above and 1.52 or -0.96)
    q.state.floor = above and 0 or Plan.level
    for _ = 1, 180 do
        advance(sim, p, 1)
        assert(p.state.climb == site.id)
        assert(not sim.world.occupants:occupied(p, p.x, p.z, p.state.lift))
    end
    assert(not p.transfer and p.x == x and p.z == z and p.state.grip == 1)
    sim:leave(2)
    assert(sim:action(p, "use"))
    advance(sim, p, 140)
    assert(not p.state.climb and p.state.floor == q.state.floor)
end

-- Checkpointing must leave the live climb intact, while a reconnect restores only a supported pose.
local function reconnect(site, above)
    local store = {}
    function store:read(name) return self[name] end
    function store:write(name, data) self[name] = data return true end
    local sim, p = approach(site, above, store)
    p.created, p.characterName, p.characterAge = true, "Nora Küster", 32
    assert(sim:action(p, "use"))
    advance(sim, p, 180)
    advance(sim, p, 82, above and -1 or 1)
    local exit, floor = Ladder.exit(p.state)
    assert(sim:flush() and p.state.climb == site.id)
    sim:leave(1)
    local back = assert(sim:join(1, p.name))
    assert(back.restored and back.created and back.x == exit.x and back.z == exit.z)
    assert(back.state.floor == floor and not back.state.lift and not back.state.climb)
    assert(not Levels.view(sim.world, floor):blocked(back.x, back.z, Game.radius))
    sim:leave(1)
    local q = assert(sim:join(2, "Emil"))
    q.x, q.z, q.state.floor = exit.x, exit.z, floor
    sim:step()
    back = assert(sim:join(1, p.name))
    assert(back.state.floor == floor and (back.x-exit.x)^2 + (back.z-exit.z)^2 >= (2*Game.radius)^2 - 1e-8)
    assert(not Levels.view(sim.world, floor):blocked(back.x, back.z, Game.radius))
    sim:leave(2)
    back.x, back.z = exit.x, exit.z
    assert(sim:action(back, "use"))
    advance(sim, back, 15)
    assert(sim:action(back, "travel:kai"))
    assert(not back.transfer and not back.state.climb and not back.state.lift and back.state.floor == 0)
    assert(abs(back.x) < 4 and abs(back.z-6) < 4)
end

for _, site in ipairs(Plan.sites) do
    for _, above in ipairs({true, false}) do
        interrupt(site, above)
        occupied(site, above)
        obstruct(site, above)
        reconnect(site, above)
    end
    local sim, p = approach(site, false)
    for key, value in pairs({car = 1, carry = 1, bed = 1, sitting = true, device = 2,
        ragdoll = true, wave = 0.1, activity = 3, lift = 0, floor = 1}) do
        local old = p.state[key]
        p.state[key] = value
        assert(not Ladder.near(p))
        p.state[key] = old
    end
    local car = sim.world.vehicles.list[1]
    car.x, car.z = Plan.point(site, 0, Plan.anchor)
    assert(not sim:action(p, "use") and not p.state.climb)
    for _, point in ipairs({{0, -0.5}, {0, 1.65}, {0.8, 1.1}}) do
        p.x, p.z = Plan.point(site, unpack(point))
        assert(not Ladder.near(p))
    end
end
