-- The police beside the clinic: cuffs, somebody unconscious, a search on the stretcher and a tow truck at the ambulance.
local Chassis = require("games.linden.vehicles.chassis")
local Game = require("games.linden")
local Impound = require("games.linden.police.impound")
local Fleet = require("games.linden.admin.fleet")
local Kit = require("tests.luggage")
local Levels = require("games.linden.levels")
local Numbers = require("games.linden.aid.litter.numbers")
local Record = require("games.linden.economy.record")
local Recovery = require("games.linden.economy.recovery")
local Registration = require("games.linden.vehicles.registration")
local Scene = require("tests.police.scene")
local Track = require("games.linden.aid.litter.track")
local s = Scene.new()
local sim, world, officer, chief, doctor, ben, ida = s.sim, s.sim.world, s.officer, s.chief, s.doctor, s.ben, s.ida
local litters, field = world.litters, Scene.field
Scene.shift(doctor, 6)

local function aid(player, message)
    s.f.sent = {}
    s.f:send(player, "aid " .. message)
    for i = #s.f.sent, 1, -1 do
        local id, text = unpack(s.f.sent[i])
        if id == player.id and text:sub(1, 4) == "aid " then return text:sub(5) end
    end
end

local function use(player)
    sim.tick = sim.tick + 8
    return sim:action(player, "use")
end

local function faint(player)
    Recovery.asleep(sim.service, player, "wound")
    s:run(0.1)
end

local car
for _, other in pairs(world.vehicles.list) do if other.spec.litter and other.z < 0 then car = other end end
local back = car.spec.halfLength
local function at(u, v) return Chassis.point(car, u, v) end
local function stand(player, u, v, yaw)
    local x, z = at(u, v)
    s:put(player, x, z, yaw or car.yaw)
end

-- Cuffed hands help nobody, not even their own wounds, and cuffs end what is under way.
s:put(ben, field.x, field.z)
s:put(doctor, field.x, field.z + 1, 0)
faint(ben)
s:face(officer, doctor)
assert(aid(doctor, "do stanch 3") ~= "begin stanch 4" and aid(doctor, "look 3") == "begin look 2")
s:accepted(officer, "cuff " .. doctor.id .. " 1")
s:run(0.1)
assert(not doctor.care and not doctor.state.tend, "Helps on in cuffs")
assert(aid(doctor, "look 3") == "stop busy")
doctor.injury = {bleeding = 30}
doctor.wounds = 40
s:pocket(doctor, {bandage = 1})
s.f:send(doctor, "econ " .. doctor.economy.revision .. " use " .. Kit.at(doctor.economy.pocket, "bandage"))
s:run(7)
assert(not doctor.injury.dressed and Kit.count(doctor.economy.pocket, "bandage") == 1)
doctor.injury, doctor.wounds = nil, nil

-- They move no stretcher either, and let go of the one they push.
stand(doctor, 0.3, back + 0.9)
assert(Game.interaction(world, doctor, sim.players) ~= "unload" and not use(doctor) and not litters:of(car))
s:put(officer, doctor.x, doctor.z + 1.2)
s:accepted(officer, "cuff " .. doctor.id .. " 0")
stand(officer, 5, back + 6)
assert(use(doctor) and litters:of(car))
s:run(Track.seconds + 0.1)
local litter = litters:of(car)
assert(litter.stage == "push")
stand(chief, 1, back + 5)
s:put(chief, doctor.x + 0.9, doctor.z + 0.9)
s:accepted(chief, "cuff " .. doctor.id .. " 2")
assert(litter.stage == "free" and not doctor.state.carry and not litter.pusher, "Pushes on in cuffs")
s:run(0.1)
assert(Game.interaction(world, doctor, sim.players) ~= "push")
s:accepted(chief, "cuff " .. doctor.id .. " 0")

-- An ambulance without its stretcher stays where it is.
stand(chief, -2.2, 0)
s:refused(chief, "tow", "litter")

-- Somebody unconscious and in cuffs can be treated and lifted. A search on the stretcher loses nothing.
s:change(ben, function(e)
    e.pocket = Kit.fill("pocket", {apple = 2})
    e.worn = Kit.fill("worn", {})
end)
Kit.wear(ben.economy, "left", Kit.fill("suitcase", {bread = 1}))
s:put(ben, litter.x, litter.z - 1.3)
s:put(chief, ben.x + 1, ben.z)
s:accepted(chief, "cuff " .. ben.id .. " 2")
s:put(doctor, litter.x - 0.2, litter.z - 2.3, math.pi)
ben.injury = {bleeding = 30}
assert(aid(doctor, "do stanch 3") == "begin stanch 4")
s:run(4.1)
assert(not ben.injury.bleeding)
assert(aid(doctor, "do litter 3") == "begin litter 4")
s:run(4.1)
assert(Numbers.lying(ben.state) == litter.id and ben.state.cuffs == 2 and litter.patient == ben)
local before = Record.encode(ben.economy)
s:put(chief, litter.x + 1, litter.z)
s:accepted(chief, "search " .. ben.id)
assert(s:answer(chief, "bags") and Record.encode(ben.economy) == before)
local seized = #s.police.exhibits.list
s:accepted(chief, "seize " .. ben.id .. " " .. ben.economy.pocket.key .. " apple")
assert(#s.police.exhibits.list == seized + 1 and s.police.exhibits.list[1].amount == 2)
assert(not next(ben.economy.pocket.slots) and Kit.count(Kit.worn(ben.economy, "left"), "bread") == 1)
assert(Numbers.lying(ben.state) == litter.id and ben.state.ragdoll)

-- The police wakes somebody on the stretcher, but only without the clinic. The clinic takes its defibrillator.
s:refused(chief, "aid " .. ben.id, "medic")
s:put(doctor, litter.x - 1, litter.z)
s:refused(doctor, "aid " .. ben.id, "rights")
Scene.shift(doctor)
s:accepted(chief, "aid " .. ben.id)
assert(aid(chief, "look 3") == "stop busy", "Two kinds of first aid at once")
s:run(9.5)
assert(ben.economy.rest == 0 and not ben.state.ragdoll and Numbers.lying(ben.state) == litter.id)
ben.wounds, ben.state.influence = 60, require("games.linden.combat.wounds").visible({wounds = 60})
assert(aid(chief, "look 3") == "begin look 2")
faint(ida)
s:put(ida, chief.x, chief.z + 1.5)
s:refused(chief, "aid " .. ida.id, "busy")
s:run(2.1)
Scene.shift(doctor, 6)

-- Somebody in cuffs stays in the ambulance while the police is around. The car is not towed either.
litter.stage, litter.pusher = "car", nil
s:run(0.1)
stand(chief, -2.2, 0)
assert(not use(ben) and litters:inside(ben) == car, "Walked away in cuffs")
s:refused(chief, "tow", "litter")
s:put(chief, field.x, field.z)
s:put(officer, field.x, field.z + 4)
assert(use(ben) and not ben.state.bed, "Nobody is trapped without an officer")
s:run(0.1)

-- With everything back inside the ambulance is a car like any other, and its stretcher stays in the yard with it.
for _, yard in ipairs(Impound.yards) do
    for i, bay in ipairs(yard.bays) do assert(Fleet.clear(world, car.kind, bay), yard.name .. " " .. i) end
end
stand(chief, -2.2, 0)
s:accepted(chief, "tow")
s:run(6.2)
assert(s:answer(chief, "towed")[1]:find(Registration.read(car), 1, true) and car.impound and car.locked)
stand(doctor, 0.3, back + 0.9)
s.f.sent = {}
assert(not use(doctor) and not litters:of(car), "Took the stretcher out of a towed ambulance")
assert(s.f.sent[#s.f.sent][2] == "aid stop locked", s.f.sent[#s.f.sent][2])
assert(Levels.same(chief, doctor))
s:close()
print("PASS custody")
