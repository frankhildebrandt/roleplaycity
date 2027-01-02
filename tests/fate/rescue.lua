-- The people around somebody who may die: the police in place of the clinic, the airport and the stretcher.
local Arrivals = require("games.linden.klint.airport.arrivals")
local Chassis = require("games.linden.vehicles.chassis")
local Scene = require("tests.police.scene")
local Track = require("games.linden.aid.litter.track")
local Wounds = require("games.linden.combat.wounds")

-- Ben under the flag, the clinic on duty and nobody hungry.
local function new()
    local s = Scene.new()
    s.boss = s.f:join(6, "Ada")
    s.boss.teamRoles = {leadership = true}
    s:put(s.boss, Scene.field.x, Scene.field.z + 70)
    Scene.shift(s.doctor, 7)
    s.f:send(s.boss, "fate flag " .. s.ben.number .. " Vereinbart")
    return s
end

local function feed(s)
    for _, player in pairs(s.sim.players) do player.economy.hunger, player.economy.thirst = 0, 0 end
end

local function shoot(s, player)
    feed(s)
    Wounds.inflict(s.sim.service, player, 100, "shot")
end

local function doom(s)
    shoot(s, s.ben)
    assert(s.ben.faint.doomed)
end

-- First aid that the police has begun in time holds the death like the defibrillator, also if the clinic comes on duty
-- meanwhile. Stopping it does not.
local function police(stop)
    local s = new()
    doom(s)
    Scene.shift(s.doctor)
    s.f:advance(s.ben.economy.rest - 6)
    s:face(s.officer, s.ben)
    s:accepted(s.officer, "aid 3")
    s:run(7)
    assert(not s.ben.dead and s.ben.economy.rest == 1)
    Scene.shift(s.doctor, 7)
    if stop then s.police:stop(s.officer) end
    s:run(2)
    assert(stop and s.ben.dead or not stop and not s.ben.dead and s.ben.economy.rest == 0)
end
police(false)
police(true)

-- A crash right after the rescue must not bring the deadly countdown back. Ben's own time stands still until then.
local function crash()
    local s = new()
    doom(s)
    Scene.shift(s.doctor)
    s:face(s.officer, s.ben)
    s:accepted(s.officer, "aid 3")
    while s.police:working(s.officer) do
        s.ben.economy.ticks = 0
        s:run(1 / 60)
    end
    assert(s.ben.economy.rest == 1)
    local record = s.f.store:read("Ben")
    assert(record:find("@health", 1, true) and not record:find("doomed", 1, true), "The rescue is not in the profile")
end
crash()

-- A patient from the clinic is not the one who could come, and neither is an unconscious colleague.
local s = new()
Scene.shift(s.ben, 7)
doom(s)
s:face(s.officer, s.ben)
s:refused(s.officer, "aid 3", "medic")
shoot(s, s.doctor)
s:accepted(s.officer, "aid 3")

-- Nobody has helped somebody who is gone in the meantime.
s:run(2)
s.sim:leave(3)
s.ben = s.f:join(3, "Ben", true)
s:run(.2)
assert(s:answer(s.officer, "refused")[1] == "refused far" and s.ben.faint.doomed)

-- The airport waits until the clinic has done its work.
s = new()
s.ben.whitelisted, s.ben.teamRoles = true, {}
doom(s)
s:run(2)
assert(not Arrivals.zone(s.ben.x, s.ben.z) and s.ben.whitelisted)
s.f:send(s.boss, "fate lift " .. s.ben.number .. " Doch nicht")
s:run(2)
assert(Arrivals.zone(s.ben.x, s.ben.z) and not s.ben.whitelisted)

-- A dead body lies on the stretcher only for a while, so the ambulance stays in service.
s = new()
local world, doctor, ben, car = s.sim.world, s.doctor, s.ben, nil
for _, other in pairs(world.vehicles.list) do if other.spec.litter and other.z < 0 then car = other end end
local function behind(distance)
    local x, z = Chassis.point(car, 0.3, car.spec.halfLength + distance)
    s:put(doctor, x, z, car.yaw)
end
behind(0.9)
s.sim.tick = s.sim.tick + 8
assert(s.sim:action(doctor, "use"))
s:run(Track.seconds + 0.1)
local litter = world.litters:of(car)
behind(5)
world.litters:release(litter)
s:run(.1)
for _ = 1, 590 do world.litters:step(1) end
s:put(ben, litter.x, litter.z - 1.3)
doom(s)
s.f:send(ben, "fate end ask")
s.sim.tick = s.sim.tick + 60
s.f:send(ben, "fate end yes")
s:put(doctor, litter.x - 0.2, litter.z - 2.3, math.pi)
s.f:send(doctor, "aid do litter 3")
s:run(4.2)
assert(ben.dead and litter.patient == ben)
for _ = 1, 590 do world.litters:step(1) end
assert(litter.patient == ben)
for _ = 1, 20 do world.litters:step(1) end
assert(not litter.patient and not ben.state.bed and ben.state.ragdoll and ben.dead)
for _ = 1, 610 do world.litters:step(1) end
assert(not world.litters:of(car), "The stretcher is back in its ambulance")
