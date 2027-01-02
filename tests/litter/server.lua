-- The stretcher on the server: out of the ambulance, along the pavement, with somebody on it, and back in.
local Game = require("games.linden")
local Aid = require("games.linden.aid")
local Chassis = require("games.linden.vehicles.chassis")
local Exchange = require("games.linden.social.exchange")
local Kit = require("tests.luggage")
local Levels = require("games.linden.levels")
local Needs = require("games.linden.economy.needs")
local Numbers = require("games.linden.aid.litter.numbers")
local Posture = require("games.linden.posture")
local Recovery = require("games.linden.economy.recovery")
local Save = require("games.linden.character.save")
local Simulation = require("engine.simulation")
local Stretchers = require("games.linden.replication.stretchers")
local Track = require("games.linden.aid.litter.track")
local Reach = require("games.linden.aid.reach")
local pi = math.pi

local sim = Simulation.new(Game)
local sent = {}
sim.service = Exchange.new(sim, function(id, text) sent[#sent+1] = {id = id, text = text} end)
sim.world.exchange = sim.service
local world, litters = sim.world, sim.world.litters
local function said(id, text)
    for i = #sent, 1, -1 do if sent[i].id == id and sent[i].text == text then return true end end
end

local car
for _, other in pairs(world.vehicles.list) do if other.kind == 17 and other.z < 0 then car = other end end
assert(car and car.station == 2 and car.spec.litter, "No ambulance at the clinic of Lindenholm")

local function join(id, u, v, duty)
    local player = assert(sim:join(id, "Helfer " .. id))
    player.created, player.characterName, player.characterAge = true, "Lena Beispiel", 30
    player.state.duty = duty
    player.x, player.z = Chassis.point(car, u, v)
    player.yaw = car.yaw
    world.occupants:update(player)
    return player
end

local function run(seconds, moves)
    for _ = 1, math.floor(seconds * 60 + 0.5) do
        for player, move in pairs(moves or {}) do sim:input(player, move) end
        sim:step()
    end
end

local function use(player)
    sim.tick = sim.tick + 8
    return sim:action(player, "use")
end

local back = car.spec.halfLength
local medic, patient, guest = join(1, 0.3, back + 0.9, 6), join(2, -2.6, back + 3.2), join(3, 0.3, back + 9)
assert(Game.interaction(world, medic, sim.players) == "unload")
guest.x, guest.z = Chassis.point(car, 0.3, back + 0.8)
assert(Game.interaction(world, guest, sim.players) ~= "unload", "Only the clinic takes the stretcher out")
guest.x, guest.z = Chassis.point(car, 4, back + 9)
world.occupants:update(guest)

-- Full hands move neither the stretcher out nor one on the ground.
Kit.wear(medic.economy, "left", Kit.fill("suitcase", {}))
assert(not use(medic) and not litters:of(car) and said(1, "econ note hands"))
medic.economy.worn = Kit.fill("worn", {})

-- Out of the car. The pusher walks back in front of it and nobody can steer meanwhile.
assert(use(medic), "The stretcher stays in the car: " .. tostring(sent[#sent] and sent[#sent].text))
local litter = litters:of(car)
assert(litter and litter.stage == "out" and Numbers.pushing(medic.state) == litter.id)
assert(not use(medic), "Nothing interrupts the way out")
run(Track.seconds / 2, {[medic] = {x = 1, z = 0}})
assert(litter.stage == "out" and litter.y > car.y + 0.5, "It rolls out at the height of the floor")
run(Track.seconds / 2 + 0.1)
assert(litter.stage == "push")
local function apart(a, b) return math.sqrt((a.x - b.x)^2 + (a.z - b.z)^2) end
assert(math.abs(apart(litter, medic) - Track.lead) < 0.01)
assert(math.abs(litter.y - world:height(litter.x, litter.z)) < 0.15)

-- Nothing gets into the hands on the way, and nobody lies down in another way than on the back.
medic.economy.pocket = Kit.fill("pocket", {knife = 1, apple = 1})
for _, action in ipairs({"use " .. Kit.at(medic.economy.pocket, "knife"), "drop pocket 1 worn 3"}) do
    sim.tick = sim.tick + 60
    sim.service:receive(medic, "econ " .. medic.economy.revision .. " " .. action)
    assert(sent[#sent].text:match("^econ state busy "), action .. ": " .. sent[#sent].text)
    assert(not medic.state.weapon and not next(medic.economy.worn.slots))
end

-- It follows its pusher, at a walk and never through the car in front.
run(1.2, {[medic] = {x = math.sin(car.yaw), z = -math.cos(car.yaw), run = true}})
assert(apart(car, litter) > back + 0.9, "Pushed the stretcher into the ambulance")
local x, z = medic.x, medic.z
run(3, {[medic] = {x = 1, z = 0, run = true}})
assert(medic.x - x > 2, ("Moved %.2f m only"):format(medic.x - x))
assert(medic.speed <= 3.26, "Too fast behind a stretcher")
assert(litter.x > medic.x + 1.3, "The stretcher goes first")
assert(math.abs(apart(litter, medic) - Track.lead) < 0.06)

-- Nobody walks through it.
guest.x, guest.z, guest.state.floor = litter.x, litter.z + 2.2, 0
world.occupants:update(guest)
run(1.5, {[guest] = {x = 0, z = -1}})
assert(guest.z - litter.z > 0.55, "Walked through a stretcher")

-- Down beside somebody unconscious, and up with that person.
assert(Game.interaction(world, medic, sim.players) == "park", tostring(Game.interaction(world, medic, sim.players)))
assert(use(medic) and litter.stage == "free" and not medic.state.carry)
patient.x, patient.z = litter.x, litter.z - 1.3
patient.economy.rest = Needs.rescue
patient.faint = {cause = "wound", served = true, lying = 0}
Recovery.collapse(sim.service, patient)
patient.x, patient.z = litter.x, litter.z - 1.3
world.occupants:update(patient)
medic.x, medic.z = litter.x - 0.2, litter.z - 2.3
medic.yaw = pi
run(0.1)
Aid.receive(sim.service, medic, "do litter 2")
assert(medic.care, "Cannot lift the patient: " .. sent[#sent].text)
run(4.2)
assert(said(1, "aid done litter"))
assert(Numbers.lying(patient.state) == litter.id and patient.state.ragdoll and litter.patient == patient)
assert(apart(patient, litter) < 0.01)
assert(not use(patient), "Nobody unconscious gets up")

-- The snapshot carries an unconscious person on a stretcher and the one who pushes it.
local read = Posture.read({floor = 0, sitting = false, wave = 0}, Posture.encode(patient.state):sub(2))
assert(read and read.ragdoll and read.bed == patient.state.bed)
local wrong = {floor = 0, ragdoll = true, bed = 7, walk = 1}
assert(not Posture.read({floor = 0, sitting = false, wave = 0}, Posture.encode(wrong):sub(2)), "Unconscious in a bed")

-- The profile keeps a place to stand.
assert(patient.standing and Save.encode(patient), "Cannot save somebody on a stretcher")
medic.x, medic.z = litter.x - 0.2, litter.z - 1
world.occupants:update(medic)
assert(use(medic) and litter.stage == "push", sent[#sent].text)
read = Posture.read({floor = 0, sitting = false, wave = 0}, Posture.encode(medic.state):sub(2))
assert(read and Numbers.pushing(read) == litter.id)
run(1, {[medic] = {x = 0, z = 1}})
assert(apart(patient, litter) < 0.01 and apart(patient.standing, medic) < 0.1, "The patient does not come along")

-- Back to the car and in.
medic.x, medic.z = Chassis.point(car, 0.33, back + 3.4)
medic.yaw = car.yaw
run(0.1)
local verb = Game.interaction(world, medic, sim.players)
assert(verb == "load", "Expected to load the stretcher, got " .. tostring(verb))
assert(use(medic) and litter.stage == "in")
run(Track.seconds + 0.1)
assert(litter.stage == "car" and not medic.state.carry and litter.patient == patient)
assert(litters:inside(patient) == car)
local u, v = Chassis.point(car, car.spec.litter.x, car.spec.litter.z)
assert(math.abs(patient.x - u) < 0.05 and math.abs(patient.z - v) < 0.05)
assert(not world.vehicles:blocked(medic.x, medic.z, 0.32), "Left the medic inside the car")

-- Treatment from the seat beside it, never through the wall.
medic.x, medic.z = Chassis.point(car, 1.7, 1.7)
assert(not Reach.to(world, medic, patient))
require("games.linden.vehicles.riders").board(car, medic, 4)
medic.standing = {x = medic.x, z = medic.z, yaw = 0, floor = 0}
run(0.1)
assert(Reach.find(world, medic, sim.players) == patient)
medic.economy.pocket = Kit.fill("pocket", {defi = 1})
Aid.receive(sim.service, medic, "do defi 2")
assert(medic.care, "Cannot help in the ambulance: " .. sent[#sent].text)
run(8.2)
assert(patient.economy.rest == 0 and not patient.state.ragdoll, "Still unconscious")
assert(Numbers.lying(patient.state), "Fell off the stretcher while waking up")

-- The stretcher moves with the car, and nobody gets up on the way.
car.x, car.speed = car.x + 1, 8
run(0.1)
assert(math.abs(patient.x - (u + 1)) < 0.3)
assert(not use(patient), "Got up in a moving ambulance")
car.x, car.speed = car.x - 1, 0
run(0.1)
assert(use(patient), "Cannot leave the ambulance")
assert(not patient.state.bed and not patient.aboard and not litters:of(car), "The empty stretcher still has a record")
run(0.1)
assert(not world.vehicles:blocked(patient.x, patient.z, 0.3))

-- Messages for the clients, changes only and the whole list for newcomers.
world.vehicles:leave(medic)
medic.x, medic.z = Chassis.point(car, 0.3, back + 0.9)
patient.x, patient.z = Chassis.point(car, 5, back + 8)
world.occupants:update(medic) world.occupants:update(patient)
litters.news = {}
assert(use(medic), "No second time: " .. sent[#sent].text)
local mirror = {list = {}, add = litters.add}
local changes, all = Stretchers.diff(litters, true)
assert(#changes == 1 and #all == 1 and changes[1] == all[1])
assert(Stretchers.receive(mirror, changes[1]))
local copy = next(mirror.list) and mirror.list[next(mirror.list)]
assert(copy.stage == "out" and copy.car == car.id)
assert(not Stretchers.diff(litters, false))
assert(not Stretchers.receive(mirror, "obj L 44 1 c 0 1 1 1 0") and not Stretchers.receive(mirror, "obj L 1 1 z 0 1 1 1 0"))

-- Whoever disappears on the way out leaves the stretcher in its car.
run(0.5)
require("games.linden.runtime").depart(world, medic)
sim.players[1] = nil
run(0.1)
assert(not litters:of(car), "Lost the stretcher with its pusher")
changes = Stretchers.diff(litters, false)
assert(Stretchers.receive(mirror, changes[1]) and not next(mirror.list))

-- Lie down without help, and a car that disappears leaves everybody on the road.
local id = 1
litter = litters:add(id, car.id)
litter.vehicle, litter.stage = car, "free"
litter.x, litter.z, litter.yaw = Chassis.point(car, 0.3, back + 2), nil, 0
litter.x, litter.z = Chassis.point(car, 0.3, back + 2)
run(0.1)
patient.x, patient.z = litter.x + 0.8, litter.z
world.occupants:update(patient)
assert(Game.interaction(world, patient, sim.players) == "rest")
assert(use(patient) and litter.patient == patient)
-- Somebody awake who had let themselves fall gets up from it with the same key.
assert(use(patient) and not patient.state.bed)
patient.state.ragdoll = true
assert(litters:lay(litter, patient) and not patient.state.ragdoll)
assert(use(patient) and not patient.state.bed and not patient.state.ragdoll)
assert(litters:lay(litter, patient))
world.vehicles.list[car.id] = nil
litter.stage = "car"
run(0.1)
assert(not patient.state.bed and not litters.list[id], "The patient is gone with the car")
world.vehicles.list[car.id] = car

-- An empty one returns to its ambulance after a while.
litter = litters:add(id, car.id)
litter.vehicle, litter.stage, litter.x, litter.z = car, "free", car.x + 6, car.z + 7
run(0.1)
assert(litters.list[id])
litter.idle = 600
run(0.1)
assert(not litters.list[id])
assert(Levels.same(patient, guest))
