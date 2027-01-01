-- Cuffs, ankle monitors, papers, bags, cars and first aid.
local Kit = require("tests.luggage")
local Scene = require("tests.police.scene")
local Game = require("games.linden")
local s = Scene.new()
local sim, f, chief, officer, ben, ida, doctor = s.sim, s.f, s.chief, s.officer, s.ben, s.ida, s.doctor
local function act(player, action)
    sim.tick = sim.tick + 10
    return sim:action(player, action)
end

-- Only somebody on duty, close by and facing a person who stands still.
s:ask(ida, "cuff " .. ben.id .. " 1")
assert(not ben.state.cuffs and #f.sent == 0)
s:refused(officer, "cuff " .. ben.id .. " 1", "far")
s:face(officer, ben)
ben.speed = 5
s:refused(officer, "cuff " .. ben.id .. " 1", "running")
ben.speed = 0
s:pocket(ben, {pistol = 1, water = 2})
f:action(ben, "use " .. Kit.at(ben.economy.pocket, "pistol"), "drawn")
s:refused(officer, "cuff " .. ben.id .. " 1", "armed")
s:refused(officer, "search " .. ben.id, "cuffs")
f:action(ben, "use " .. Kit.at(ben.economy.pocket, "pistol"), "holstered")
s:refused(officer, "cuff " .. ben.id .. " 3", "invalid")
s:refused(officer, "cuff 99 1", "far")
s:refused(officer, "cuff " .. officer.id .. " 1", "far")
ben.device, ben.state.device = 1, 1
s:accepted(officer, "cuff " .. ben.id .. " 2")
assert(ben.state.cuffs == 2 and not ben.state.device and s:answer(ben, "told")[1] == "told cuff2")

-- Cuffed hands neither draw, nor phone, nor drive, nor change clothes. A fine can still be paid.
f:action(ben, "use " .. Kit.at(ben.economy.pocket, "pistol"), "busy")
f:send(ben, "device 1")
assert(not ben.state.device)
f:send(ben, "text " .. ida.number .. " Hilfe")
assert(f.inbox[ben.id].alert)
for _, action in ipairs({"jump", "duty", "latch", "take", "wave", "emote:3", "ch:" .. ben.state.look, "bus:1"}) do
    assert(act(ben, action) == false, action)
end
assert(not Game.characters.equip(ben, ben.state.look))
assert(act(ben, "walk:2") and act(ben, "voice"))
f:action(ben, "fine 77", "settled")

-- Nobody runs in cuffs. An ankle monitor slows nobody down.
local function pace()
    s:put(ben, Scene.field.x, Scene.field.z + 60)
    local fastest = 0
    for _ = 1, 90 do
        sim:input(ben, {x = 0, z = 1, run = true, control = true})
        sim:step()
        fastest = math.max(fastest, ben.speed)
    end
    ben.move = nil
    return fastest
end
assert(math.abs(pace() - 3.25) < 0.01, ben.speed)
s:face(officer, ben)
s:run(0.1)
s:refused(officer, "tag " .. ben.id .. " 30", "invalid")
s:refused(officer, "tag " .. ben.id, "invalid")
s:accepted(officer, "tag " .. ben.id .. " 50")
assert(ben.state.monitor == 1 and s:answer(ben, "told")[1] == "told tag 50")
s:accepted(officer, "cuff " .. ben.id .. " 0")
assert(ben.state.monitor == 1 and pace() > 5)
s:face(officer, ben)
s:run(0.1)
s:accepted(officer, "cuff " .. ben.id .. " 2")
s:accepted(officer, "tag " .. ben.id .. " 0")
assert(not ben.state.monitor and ben.state.cuffs == 2 and s:answer(ben, "told")[1] == "told tag 0")

-- The papers name the person, whom the officer does not know otherwise.
s:accepted(officer, "papers " .. ben.id)
local card = s:answer(officer, "card")
assert(card[2]:match("^3\t" .. ben.number .. "\t29\t0\t1\t0\t"), card[2])
assert(s:answer(ben, "told")[1] == "told papers")

-- A search lists the bags with the number of the weapon. What is taken away lands in the evidence room.
s:accepted(officer, "search " .. ben.id)
local bags = s:answer(officer, "bags")
local serial = assert(table.concat(bags, "\n"):match("pocket\tpistol\t1\t(TV%-%d%d%d%d%d)\tpocket\t0"))
assert(bags[2] == ben.id .. "\t" .. ben.economy.cash)
s:refused(officer, "seize " .. ben.id .. " worn pistol", "gone")
s:refused(officer, "seize " .. ben.id .. " wallet pistol", "gone")
local revision = ben.economy.revision
s:accepted(officer, "seize " .. ben.id .. " pocket pistol")
assert(Kit.count(ben.economy.pocket, "pistol") == 0 and Kit.count(ben.economy.pocket, "water") == 2 and ben.economy.revision > revision)
assert(f.inbox[ben.id].economy.state.revision == ben.economy.revision)
local exhibit = s.police.exhibits.list[1]
assert(exhibit.serial == serial and exhibit.person == ben.number and s.police.firearms.bySerial[serial].state == 3)
s:accepted(officer, "seize " .. ben.id .. " pocket water")
assert(s.police.exhibits.list[2].amount == 2 and not next(ben.economy.pocket.slots))
ben.economy.cash = 1234
s:accepted(officer, "seize " .. ben.id .. " cash")
assert(ben.economy.cash == 0 and s.police.exhibits.list[3].amount == 1234)
s:refused(officer, "seize " .. ben.id .. " cash", "gone")

-- A failed save changes neither the bag nor the evidence room.
s:pocket(ben, {water = 1})
f.store.failed = true
s:refused(officer, "seize " .. ben.id .. " pocket water", "error")
f.store.failed = nil
assert(Kit.count(ben.economy.pocket, "water") == 1 and #s.police.exhibits.list == 3)

-- Cuffs are still there after a disconnect, and nobody loses them because the police is away.
sim:leave(ben.id)
assert(s.police.bonds.kept[ben.number].cuffs == 2)
ben = f:join(3, "Ben")
assert(ben.state.cuffs == 2)
Scene.shift(chief)
Scene.shift(officer)
s:run(90)
assert(ben.state.cuffs == 2 and s.police.bonds.kept[ben.number].cuffs == 2)
Scene.shift(chief, 5)
Scene.shift(officer, 1)
s:face(officer, ben)
s:accepted(officer, "cuff " .. ben.id .. " 0")
assert(not s.police.bonds.kept[ben.number])

-- Into a car and out of it again. The wheel stays out of reach.
local car = sim.world.vehicles.list[1]
local c, n = math.cos(car.yaw), math.sin(car.yaw)
local side = car.spec.halfWidth + 0.6
s:put(ben, car.x + side * c, car.z - side * n)
s:put(officer, car.x + (side + 1) * c, car.z - (side + 1) * n)
s:refused(officer, "load " .. ben.id, "cuffs")
s:accepted(officer, "cuff " .. ben.id .. " 1")
s:accepted(officer, "load " .. ben.id)
assert(ben.state.car == car.id and ben.state.seat > 1 and car.driver == nil)
s:accepted(officer, "papers " .. ben.id)
assert(act(ben, "ride") == false and ben.state.car == car.id)
s:accepted(officer, "unload " .. ben.id)
assert(not ben.state.car)
s:put(ben, car.x + side * c, car.z - side * n)
s:accepted(officer, "load " .. ben.id)
s:put(officer, Scene.field.x, Scene.field.z)
assert(act(ben, "ride") and not ben.state.car, "Nobody is trapped without an officer")
s:face(officer, ben)
s:accepted(officer, "cuff " .. ben.id .. " 0")
assert(not ben.state.cuffs)

-- The police helps an unconscious person only while the clinic is away. Walking off ends it.
s:put(ida, Scene.field.x, Scene.field.z)
require("games.linden.economy.recovery").asleep(sim.service, ida)
ida.economy.rest = 100
Scene.shift(doctor, 6)
s:face(officer, ida)
s:refused(officer, "aid " .. ida.id, "medic")
Scene.shift(doctor)
s:refused(officer, "aid " .. ben.id, "awake")
s:accepted(officer, "aid " .. ida.id)
s:run(2)
s:put(officer, officer.x + 2, officer.z)
f.sent = {}
s:run(0.2)
assert(s:answer(officer, "refused")[1] == "refused left" and ida.economy.rest > 90)
s:face(officer, ida)
s:accepted(officer, "aid " .. ida.id)
s:run(10)
assert(ida.economy.rest == 0 and not ida.state.ragdoll)
s:close()
