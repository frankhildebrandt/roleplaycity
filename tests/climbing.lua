local Game = require("games.linden")
local Climbing = require("games.linden.climbing")
local Footing = require("games.linden.footing")
local Levels = require("games.linden.levels")
local Posture = require("games.linden.posture")
local Simulation = require("engine.simulation")
local abs = math.abs

local sim = Simulation.new(Game)
local p = assert(sim:join(1, "Nora"))

local function put(x, z, yaw, floor)
    p.x, p.z, p.yaw, p.state.floor, p.state.lift, p.vertical, p.perched = x, z, yaw, floor or 0, nil, nil, nil
    p.state.ragdoll, p.down, p.climbing, p.state.activity, p.state.remaining = nil, nil, nil, nil, nil
end

local function foot() return Levels.view(sim.world, p.state.floor):height(p.x, p.z) + (p.state.lift or 0) end

local function run(ticks, move)
    for _ = 1, ticks do
        sim:input(p, move)
        sim:step()
    end
end

-- Put boxes of our own on the open apron of the airport.
local x, z = 100, 13128
local ground = sim.world:height(x, z)
local solids = {}
sim.world.labor = {hidden = {}, visit = function(_, left, back, right, front, visit)
    for _, box in ipairs(solids) do
        if box.x + box.w/2 > left and box.x - box.w/2 < right and box.z + box.d/2 > back and box.z - box.d/2 < front
            and visit(box) then return true end
    end
end}
local function box(z1, z2, h)
    solids[#solids+1] = {x = x, y = ground, z = (z1+z2)/2, w = 6, h = h, d = z2-z1, volume = true}
end

-- A deep crate carries the climber, who walks on it, jumps on it and steps down on the other side.
box(z - 3, z - 0.8, 1.7)
put(x, z, 0)
run(1)
assert(not Climbing.edge(sim.world, x, z, math.pi, ground), "open ground has no edge")
assert(sim:action(p, "jump") and p.climbing and p.state.activity == Climbing.activity)
assert(not sim:action(p, "jump") and not sim:action(p, "wave"))
local last = foot()
for _ = 1, 80 do
    sim:step()
    assert(foot() >= last - 0.03 and foot() - last < 0.08, "the way up has no jumps")
    last = foot()
end
assert(not p.climbing and p.perched and abs(foot() - ground - 1.7) < 0.02 and p.z < z - 0.8)
run(30)
assert(abs(foot() - ground - 1.7) < 0.02, "the top carries")
assert(sim:action(p, "jump") and not p.climbing)
run(12)
assert(foot() > ground + 2)
run(60)
assert(abs(foot() - ground - 1.7) < 0.02)
run(140, {x = 0, z = -1})
assert(not p.state.lift and p.z < z - 3 - Game.radius + 0.01, "walked off the far side")
assert(not sim.world:blocked(p.x, p.z, Game.radius))

-- Nobody stays on a railing, the way leads down behind it. Walls and high fences end the climb before it begins.
solids = {}
box(z - 0.85, z - 0.8, 1.1)
put(x, z, 0)
assert(sim:action(p, "jump") and p.climbing)
run(150)
assert(not p.state.lift and not p.state.ragdoll and p.z < z - 0.85 - Game.radius + 0.01)
solids = {}
box(z - 0.85, z - 0.8, 2.6)
put(x, z, 0)
assert(sim:action(p, "jump") and not p.climbing)
run(90)
solids = {}
box(z - 3, z - 0.8, 1.7)
solids[2] = {x = x, y = ground + 2.6, z = z - 2, w = 6, h = 1, d = 2.4, volume = true}
put(x, z, 0)
assert(sim:action(p, "jump") and not p.climbing, "no room on top")
run(90)

-- A run-up clears a low crate, and from there the next one is within reach.
solids = {}
box(z - 2.4, z - 1, 0.5)
put(x, z, 0)
run(20, {x = 0, z = -1})
assert(sim:action(p, "jump"))
run(40, {x = 0, z = -1})
assert(foot() > ground + 0.45 and p.z < z - 1)

-- Over the parapet of the hotel the way leads down to the street, not into the storeys below.
solids = {}
local hotel
for _, b in ipairs(require("games.linden.klint.homes.stock").all()) do hotel = b.id == "layover-hotel" and b or hotel end
local px, pz = hotel:point(hotel.w/2 - 0.75, 0)
local ox, oz = hotel:point(hotel.w/2 + 5, 0)
put(px, pz, math.atan2(px - ox, pz - oz), hotel.top)
sim.world.labor = nil
assert(Footing.open(p) and sim:action(p, "jump") and p.climbing, "the parapet is within reach")
for _ = 1, 400 do
    sim:step()
    if p.state.ragdoll then break end
end
assert(p.state.ragdoll and p.state.impact > 10, "a fall from the roof hurts")
assert(p.state.floor == 0 and not p.state.lift and not Levels.supports(sim.world.objects, 1, p.x, p.z))

-- The whole posture of a climber fits the snapshot.
local state = {activity = Climbing.activity, remaining = Climbing.duration, lift = 1.2, wave = 0, walk = 2}
local copy = assert(Posture.read({wave = 0}, Posture.encode(state):sub(2)))
assert(copy.activity == Climbing.activity and abs(copy.remaining - Climbing.duration) < 0.021 and abs(copy.lift - 1.2) < 0.006)
