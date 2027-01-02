local Game = require("games.linden")
local Interest = require("engine.interest")
local Snapshots = require("engine.snapshots")
local Simulation = require("engine.simulation")
local Crowd = {}
local speeds = {1.55, 3.25, 5.8, 7.6}

-- Prescribed server paths keep all codecs on exactly the same samples. No sockets or scene loading.
function Crowd.new(group)
    local sim = {game = Game, players = {}, count = Game.capacity, tick = 0, input = Simulation.input,
                 interest = Interest.new(Game.layout.size), world = {}, group = group}
    sim.present = sim.players
    for id = 1, sim.count do
        local p = Game.spawn(id, ("Visitor%09d"):format(id))
        p.snapshots = Snapshots.new()
        sim.players[id] = p
    end
    function sim.world:openDoorsNear(_, _, visit)
        if sim.tick % 180 < 90 then visit(12) end
        visit(27)
    end
    return sim
end

-- Some visitors walk back and forth, others take a bend. Every twelfth person waves occasionally.
function Crowd.step(sim, tick)
    sim.tick = tick
    for id, p in ipairs(sim.players) do
        local phase = (tick + id * 17) % 360
        local speed = speeds[1 + id % 4]
        local along = math.min(phase, 150, 330 - phase)
        local still = sim.group == "idle" or sim.group == "mixed" and id % 3 == 0
        local step = still and 0 or speed * math.max(0, along) / 60
        local theta = id * 0.73
        local x, z = (id % 16 - 8) * 1.5, (math.floor((id - 1) / 16) - 4) * 1.5
        if sim.group == "edge" then x, z = x * 10, z * 10 end
        if sim.group == "spread" then x = x + math.floor((id - 1) / 8) * 150 end
        if id % 2 == 0 then
            theta = theta + step / 7
            p.x, p.z = x + 7 * math.cos(theta), z - 7 * math.sin(theta)
        else
            p.x, p.z = x - step * math.sin(theta), z - step * math.cos(theta)
        end
        p.speed = (still or phase >= 330 or (phase >= 150 and phase < 180)) and 0 or speed
        p.yaw = (theta + (phase >= 180 and not still and math.pi or 0) + math.pi) % (2 * math.pi) - math.pi
        p.state.wave = not still and id % 12 == 0 and math.max(0, (120 - phase) / 60) or 0
        sim.interest:update(p)
    end
end

return Crowd
