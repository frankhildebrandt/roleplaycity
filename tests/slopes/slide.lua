-- Whoever gets onto steep ground comes down again, whatever they were doing there.
local Game = require("games.linden")
local Simulation = require("engine.simulation")
local Slide = require("games.linden.slide")
local sqrt = math.sqrt

local sim = Simulation.new(Game)
local p = assert(sim:join(1, "Mira"))

local function put(x, z)
    p.x, p.z, p.yaw, p.speed = x, z, 0, 0
    p.state.depth, p.state.lift, p.state.ragdoll, p.vertical, p.wading, p.shore, p.down = nil, nil, nil, nil, nil, nil, nil
end

-- Slide until the ground carries or the water does. Nobody gains height or speed on the way.
local function slide(move)
    local height = sim.world:height(p.x, p.z)
    for _ = 1, math.ceil(12 / sim.dt) do
        local x, z = p.x, p.z
        sim:input(p, move)
        sim:step()
        if p.state.depth or not sim.world:incline(p.x, p.z) then return true end
        local now = sim.world:height(p.x, p.z)
        assert(now <= height + 0.01, "the slope leads up")
        assert(sqrt((p.x - x)^2 + (p.z - z)^2) < 8 * sim.dt, "the slide runs away")
        height = now
    end
end

-- A sheer rock cut in the mountains, the cliff of The Breakers and a slope just above the limit.
local places = {{-2481.33, -4715.33}, {780, 12568}, {-2913.33, -4701.33}}
for _, place in ipairs(places) do
    for _, move in ipairs({{x = 0, z = 0}, {x = 0, z = 1, run = true}, {x = 0.7, z = -0.7}}) do
        put(place[1], place[2])
        assert(Slide.slope(sim.world, p), "the place is steep")
        assert(not sim:action(p, "jump"), "a steep slope gives no foothold for a jump")
        assert(slide(move), "somebody hangs on a steep slope")
    end
end

-- An unconscious body comes down as well and stays out of the water.
put(780, 12568)
assert(sim:action(p, "fall") and p.state.ragdoll)
local top = sim.world:height(p.x, p.z)
for _ = 1, math.ceil(3 / sim.dt) do sim:step() end
assert(p.state.ragdoll and sim.world:height(p.x, p.z) < top - 2 and not p.state.depth, "a body slides down to the waterline")
