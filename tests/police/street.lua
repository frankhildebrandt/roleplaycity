-- Traces, towed cars, barriers and the positions of the crew.
local Kit = require("tests.luggage")
local Scene = require("tests.police.scene")
local Impound = require("games.linden.police.impound")
local Fleet = require("games.linden.admin.fleet")
local Registration = require("games.linden.vehicles.registration")
local s = Scene.new()
local sim, f, chief, officer, ben, ida = s.sim, s.f, s.chief, s.officer, s.ben, s.ida
local police, world = s.police, sim.world
local field = Scene.field

-- Three shots from one place are one find. Only the police nearby hears about it.
s:pocket(ben, {pistol = 1})
s:put(ben, field.x, field.z)
s:put(ida, field.x, field.z - 6)
f:action(ben, "use " .. Kit.at(ben.economy.pocket, "pistol"), "drawn")
f:send(ben, "arm aim 0 0")
f.sent = {}
for _ = 1, 3 do
    f:send(ben, "arm aim 0 0")
    f:send(ben, "arm strike 0 0 0 150")
    s:run(0.6)
end
assert(#police.traces.list >= 2)
assert(ida.economy.rest > 0 or ida.wounds, "The shots hit")
local casing
for _, trace in ipairs(police.traces.list) do if trace.kind == "casing" then casing = trace end end
assert(casing.amount == 3 and casing.mark == police.firearms:of(ben.number)[1].serial)
assert(s:answer(officer, "traces") and not s:answer(ben, "traces"))
s:put(officer, 300, 80)
f.sent = {}
s:run(0.6)
assert(#s:answer(officer, "traces") == 2 and s:answer(officer, "traces")[2] == "")
s:refused(officer, "collect", "nothing")
s:put(officer, casing.x, casing.z)
s:ask(ben, "collect")
assert(#police.exhibits.list == 0)
s:accepted(officer, "collect")
assert(s:answer(officer, "packed")[1] == "packed 3 Patronenhülsen")
assert(police.exhibits.list[1].serial == casing.mark and police.exhibits.list[1].amount == 3)
-- What is left of a tie names its article in the evidence room.
for mark, title in pairs({ziptie = "Durchtrennter Kabelbinder", rope = "Durchtrenntes Seil"}) do
    police.traces:add("tie", mark, officer.x + 0.1, officer.z, 0)
    s:accepted(officer, "collect")
    assert(s:answer(officer, "packed")[1] == "packed " .. title)
end
-- The blood only fades while somebody is on duty who could find it.
local left = #police.traces.list
local pause, ticks = police.traces.pause, police.traces.ticks
Scene.shift(chief)
Scene.shift(officer)
for _ = 1, ticks / pause + 1 do police.traces:update() end
assert(#police.traces.list == left)
Scene.shift(chief, 5)
Scene.shift(officer, 1)
for _ = 1, ticks / pause + 1 do police.traces:update() end
assert(#police.traces.list == 0)

-- Every bay of both yards holds the largest car.
for _, yard in ipairs(Impound.yards) do
    for i, bay in ipairs(yard.bays) do
        assert(Fleet.clear(world, 6, bay), yard.name .. " " .. i)
    end
end

-- Cadets cannot tow. An empty car at rest goes to the yard of its island and stays locked until it is released.
local car = world.vehicles.list[1]
s:put(officer, car.x + 2, car.z)
s:refused(officer, "tow", "rights")
s:put(officer, 300, 80)
s:put(chief, car.x + 2.2, car.z)
car.speed = 3
s:refused(chief, "tow", "moving")
car.speed = 0
s:refused(chief, "free", "free")
s:accepted(chief, "tow")
assert(s:answer(chief, "task")[1] == "task tow 6")
f.sent = {}
s:run(6.2)
assert(s:answer(chief, "towed")[1] == "towed " .. Registration.of(1) .. "\tHof am Autohaus" and s:answer(chief, "done"))
assert(car.impound and car.locked and (car.x - 277.6)^2 + (car.z + 18.4)^2 < 0.01)
s:put(chief, car.x, car.z - 2)
car.holder, chief.keyed = chief, car
require("games.linden.vehicles.locks").toggle(world, chief)
assert(car.locked)
require("games.linden.vehicles.locks").drop(chief)
assert(car.locked)
s:refused(chief, "tow", "impounded")
s:accepted(chief, "free")
assert(not car.impound and not car.locked)

-- The next one takes the next bay.
police.impound:tow(world.vehicles.list[2], "Mira")
assert(world.vehicles.list[2].impound and world.vehicles.list[2].z ~= car.z)
local klint = world.vehicles.list[25]
police.impound:tow(klint, "Mira")
assert(klint.impound.yard == "Hookline Recovery" and klint.z > 10000)

-- Barriers stand in the way of people, cones do not. Everybody knows them, also who comes later.
s:put(chief, field.x, field.z, 0)
s:put(ben, field.x + 4, field.z)
s:refused(officer, "barrier 1", "rights")
f.sent = {}
s:accepted(chief, "barrier 2")
assert(s:answer(ida, "barrier") and world:blocked(field.x, field.z - 1.3, 0.3))
s:refused(chief, "barrier 2", "room")
local item = world.barriers.list[1]
assert(math.abs(item.z - (field.z - 1.3)) < 0.01)
f.sent = {}
sim:leave(ida.id)
ida = f:join(4, "Ida")
assert(s:answer(ida, "barriers")[2]:match("^1 2 "))
s:accepted(chief, "barrier 0")
assert(not world:blocked(field.x, field.z - 1.3, 0.3) and not next(world.barriers.list))
s:refused(chief, "barrier 0", "far")
s:accepted(chief, "barrier 1")
assert(not world:blocked(field.x, field.z - 1.3, 0.3))
car.x, car.z, car.y, car.speed = field.x, field.z - 1.3, world:height(field.x, field.z - 1.3), 4
police.cordon:run()
assert(not next(world.barriers.list))
car.speed, car.x = 0, field.x + 30
chief.state.floor = 1
s:refused(chief, "barrier 1", "ground")
chief.state.floor = 0
s:accepted(chief, "barrier 3")

-- The crew sees each other, nobody else does.
f.sent = {}
s:run(2.1)
local crew = s:answer(officer, "crew")
assert(#crew == 3 and not s:answer(ben, "crew") and crew[2]:match("^%d+ %d+ 1 %-?%d+ %-?%d+$"))

-- Without the police everything stays as it is.
Scene.shift(chief)
Scene.shift(officer)
s:run(90)
assert(next(world.barriers.list) and world.vehicles.list[2].impound and world.vehicles.list[2].locked and klint.locked)
police.impound:free(klint)
assert(not klint.impound and not klint.locked)
s:close()
